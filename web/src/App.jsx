import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';
import { FiSearch, FiX } from 'react-icons/fi';

import { fetchNui } from './utils/fetchNui';
import { useNuiEvent } from './utils/useNuiEvent';
import { isEnvBrowser } from './utils/misc';
import { applyAccent } from './utils/theme';
import { spring } from './utils/motion';
import { t, setLocales } from './utils/i18n';

import { Row } from './components/Row';
import { EmptyState } from './components/EmptyState';
import { Spinner } from './components/Spinner';
import { AddBar } from './components/AddBar';
import { ConfirmModal } from './components/ConfirmModal';
import { Toast } from './components/Toast';

// Browser dev mock so `bun run dev` shows a populated panel.
const MOCK = {
  items: [
    { id: 1, type: 'item', name: 'radio', scope: 'job', scopeValue: 'police', addedBy: 'console' },
    { id: 2, type: 'item', name: 'handcuffs', scope: 'job', scopeValue: 'police', addedBy: 'admin:donk' },
    { id: 3, type: 'item', name: 'lockpick', scope: 'identifier', scopeValue: 'char1:abc123def456', addedBy: 'admin:donk' },
    { id: 6, type: 'item', name: 'vip_crate', scope: 'discord', scopeValue: '112233445566778899', scopeDisplay: 'Donator', addedBy: 'console' }
  ],
  weapons: [
    { id: 4, type: 'weapon', name: 'WEAPON_PISTOL', scope: 'job', scopeValue: 'police', addedBy: 'console' },
    { id: 5, type: 'weapon', name: 'WEAPON_CARBINERIFLE', scope: 'job', scopeValue: 'ambulance', addedBy: 'admin:donk' }
  ]
};

const detectType = (name) => (name || '').trim().toUpperCase().startsWith('WEAPON_') ? 'weapon' : 'item';

export default function App() {
  const dev = isEnvBrowser();
  const [open, setOpen] = useState(dev);
  const [list, setList] = useState(dev ? MOCK : { items: [], weapons: [] });
  const [loading, setLoading] = useState(!dev);
  const [busy, setBusy] = useState(false);

  const [search, setSearch] = useState('');
  const [draft, setDraft] = useState('');
  const [scope, setScope] = useState('job');
  const [scopeValue, setScopeValue] = useState('');

  const [toast, setToast] = useState(null);
  const [confirm, setConfirm] = useState(null);
  const inputRef = useRef(null);

  const showToast = (tone, message) => setToast({ tone, message, id: Date.now() });

  const refresh = useCallback(async () => {
    const res = await fetchNui('getList');
    if (res && !res.error) {
      setList({ items: res.items || [], weapons: res.weapons || [] });
    }
  }, []);

  // ── NUI lifecycle ─────────────────────────────────────────
  useNuiEvent('open', async (data) => {
    applyAccent(data?.accent);
    setLocales(data?.locales);
    setSearch('');
    setDraft('');
    setScope('job');
    setScopeValue('');
    setConfirm(null);
    setOpen(true);
    setLoading(true);
    await refresh();
    setLoading(false);
  });

  useNuiEvent('config', (data) => applyAccent(data?.themeAccent));
  useNuiEvent('sync', () => refresh());
  useNuiEvent('close', () => setOpen(false));

  const close = useCallback(async () => {
    setOpen(false);
    await fetchNui('close');
  }, []);

  useEffect(() => {
    if (!open) return;
    const onKey = (e) => {
      if (e.key === 'Escape' && !confirm) void close();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open, close, confirm]);

  // ── Actions ───────────────────────────────────────────────
  const handleAdd = async () => {
    const name = draft.trim();
    if (!name || busy) return;
    if (!scopeValue.trim()) {
      showToast(
        'error',
        t(scope === 'job' ? 'ui.err_job' : scope === 'discord' ? 'ui.err_discord' : 'ui.err_player')
      );
      return;
    }
    const type = detectType(name);
    setBusy(true);
    const res = await fetchNui('addEntry', { type, name, scope, scopeValue: scopeValue.trim() });
    setBusy(false);
    if (res?.ok) {
      setDraft('');
      setScopeValue('');
      inputRef.current?.focus();
      await refresh();
      showToast('success', res.message || t('ui.added'));
    } else {
      showToast('error', res?.message || t('ui.add_failed'));
    }
  };

  const doRemove = async (entry) => {
    setBusy(true);
    const res = await fetchNui('removeEntry', { id: entry.id });
    setBusy(false);
    if (res?.ok) {
      await refresh();
      showToast('success', res.message || t('ui.removed'));
    } else {
      showToast('error', res?.message || t('ui.remove_failed'));
    }
  };

  const askRemove = (entry) => {
    const noun = t(
      { job: 'ui.noun_job', identifier: 'ui.noun_player', discord: 'ui.noun_discord' }[entry.scope]
        || 'ui.noun_scope'
    );
    setConfirm({
      title: t('ui.confirm_remove_title'),
      message: t('ui.confirm_remove_message', entry.name, noun, entry.scopeDisplay || entry.scopeValue),
      confirmLabel: t('ui.remove'),
      danger: true,
      onConfirm: () => doRemove(entry)
    });
  };

  // ── Derived ───────────────────────────────────────────────
  const entries = useMemo(() => {
    const items = (list.items || []).map((e) => ({ ...e, type: 'item' }));
    const weapons = (list.weapons || []).map((e) => ({ ...e, type: 'weapon' }));
    return [...items, ...weapons].sort((a, b) => a.name.localeCompare(b.name));
  }, [list]);

  const filtered = useMemo(() => {
    if (!search) return entries;
    const q = search.toLowerCase();
    return entries.filter(
      (e) =>
        e.name.toLowerCase().includes(q) ||
        (e.scopeValue && e.scopeValue.toLowerCase().includes(q)) ||
        (e.scopeDisplay && e.scopeDisplay.toLowerCase().includes(q))
    );
  }, [entries, search]);

  return (
    <AnimatePresence>
      {open && (
        <motion.div
          key="overlay"
          className="absolute inset-0 flex items-center justify-center"
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          transition={{ duration: 0.2, ease: 'easeOut' }}
        >
          {/* Panel */}
          <motion.div
            className="nex-glass nex-edge-light relative w-[min(760px,94vw)] max-h-[90vh] flex flex-col rounded-nex-lg overflow-hidden"
            initial={{ opacity: 0, scale: 0.96, y: 14 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.97, y: 8, transition: { duration: 0.18, ease: 'easeIn' } }}
            transition={{ type: 'spring', stiffness: 320, damping: 30, mass: 0.9 }}
          >
            {/* Header */}
            <div className="flex items-center justify-between px-6 py-5 border-b border-nex-border">
              <div>
                <h1 className="text-[16px] font-bold tracking-tight text-nex-bright leading-none">
                  {t('ui.title')}
                </h1>
                <p className="text-[11.5px] text-nex-muted mt-1.5 flex items-center gap-1.5">
                  <span className="inline-flex w-1.5 h-1.5 rounded-full bg-nex-success animate-glow-pulse" />
                  {t('ui.subtitle')}
                </p>
              </div>
              <motion.button
                whileHover={{ rotate: 90 }}
                whileTap={{ scale: 0.9 }}
                transition={spring}
                onClick={close}
                className="nex-btn-ghost p-2"
                title={t('ui.close_hint')}
              >
                <FiX className="w-5 h-5" />
              </motion.button>
            </div>

            {/* Search */}
            <div className="px-6 pt-5 pb-3">
              <div className="relative">
                <FiSearch
                  className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-nex-muted pointer-events-none"
                  strokeWidth={2.25}
                />
                <input
                  type="text"
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                  placeholder={t('ui.search_placeholder')}
                  className="nex-input pl-10"
                />
              </div>
            </div>

            {/* List */}
            <div className="flex-1 min-h-[240px] max-h-[44vh] overflow-y-auto overflow-x-hidden px-4 pb-2">
              {loading ? (
                <Spinner />
              ) : filtered.length === 0 ? (
                <EmptyState searching={!!search} />
              ) : (
                <div className="space-y-0.5 py-1">
                  <AnimatePresence initial={false}>
                    {filtered.map((entry, i) => (
                      <Row
                        key={entry.id}
                        entry={entry}
                        type={entry.type}
                        index={i}
                        onRemove={askRemove}
                        busy={busy}
                      />
                    ))}
                  </AnimatePresence>
                </div>
              )}
            </div>

            {/* Composer */}
            <AddBar
              scope={scope}
              onScope={setScope}
              scopeValue={scopeValue}
              onScopeValue={setScopeValue}
              draft={draft}
              onDraft={setDraft}
              busy={busy}
              onAdd={handleAdd}
              inputRef={inputRef}
            />

          </motion.div>

          {/* Remove confirmation */}
          <AnimatePresence>
            {confirm && (
              <ConfirmModal
                key="confirm"
                title={confirm.title}
                message={confirm.message}
                confirmLabel={confirm.confirmLabel}
                danger={confirm.danger}
                onCancel={() => setConfirm(null)}
                onConfirm={async () => {
                  const fn = confirm.onConfirm;
                  setConfirm(null);
                  await fn();
                }}
              />
            )}
          </AnimatePresence>

          {/* Toast */}
          <AnimatePresence>
            {toast && (
              <Toast key={toast.id} tone={toast.tone} message={toast.message} onDone={() => setToast(null)} />
            )}
          </AnimatePresence>
        </motion.div>
      )}
    </AnimatePresence>
  );
}
