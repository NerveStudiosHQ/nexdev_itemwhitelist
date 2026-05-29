import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';
import { FiShield, FiCrosshair, FiPackage, FiSearch, FiX } from 'react-icons/fi';

import { fetchNui } from './utils/fetchNui';
import { useNuiEvent } from './utils/useNuiEvent';
import { isEnvBrowser } from './utils/misc';
import { applyAccent } from './utils/theme';
import { spring, slideVariants } from './utils/motion';

import { Aurora } from './components/Aurora';
import { Segmented } from './components/Segmented';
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
    { id: 3, type: 'item', name: 'lockpick', scope: 'identifier', scopeValue: 'char1:abc123def456', addedBy: 'admin:donk' }
  ],
  weapons: [
    { id: 4, type: 'weapon', name: 'WEAPON_PISTOL', scope: 'job', scopeValue: 'police', addedBy: 'console' },
    { id: 5, type: 'weapon', name: 'WEAPON_CARBINERIFLE', scope: 'job', scopeValue: 'ambulance', addedBy: 'admin:donk' }
  ]
};

const TABS = [
  { value: 'item', label: 'Items', icon: FiPackage },
  { value: 'weapon', label: 'Weapons', icon: FiCrosshair }
];

export default function App() {
  const dev = isEnvBrowser();
  const [open, setOpen] = useState(dev);
  const [tab, setTab] = useState('item');
  const [dir, setDir] = useState(1); // tab-switch slide direction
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
    applyAccent(data?.accent); // optional server-pushed accent; no-op if absent
    setTab('item');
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

  const switchTab = (next) => {
    if (next === tab) return;
    setDir(next === 'weapon' ? 1 : -1);
    setTab(next);
  };

  // ── Actions ───────────────────────────────────────────────
  const handleAdd = async () => {
    const name = draft.trim();
    if (!name || busy) return;
    if (!scopeValue.trim()) {
      showToast('error', scope === 'job' ? 'Enter a job name' : 'Enter a server ID or identifier');
      return;
    }
    setBusy(true);
    const res = await fetchNui('addEntry', { type: tab, name, scope, scopeValue: scopeValue.trim() });
    setBusy(false);
    if (res?.ok) {
      setDraft('');
      setScopeValue('');
      inputRef.current?.focus();
      await refresh();
      showToast('success', res.message || 'Added to whitelist');
    } else {
      showToast('error', res?.message || 'Failed to add');
    }
  };

  const doRemove = async (entry) => {
    setBusy(true);
    const res = await fetchNui('removeEntry', { id: entry.id });
    setBusy(false);
    if (res?.ok) {
      await refresh();
      showToast('success', res.message || 'Removed from whitelist');
    } else {
      showToast('error', res?.message || 'Failed to remove');
    }
  };

  const askRemove = (entry) =>
    setConfirm({
      title: 'Remove from whitelist',
      message: `Stop whitelisting "${entry.name}" for ${entry.scope === 'job' ? 'job' : 'player'} ${entry.scopeValue}?`,
      confirmLabel: 'Remove',
      danger: true,
      onConfirm: () => doRemove(entry)
    });

  // ── Derived ───────────────────────────────────────────────
  const entries = tab === 'item' ? list.items : list.weapons;
  const filtered = useMemo(() => {
    if (!search) return entries;
    const q = search.toLowerCase();
    return entries.filter(
      (e) => e.name.toLowerCase().includes(q) || (e.scopeValue && e.scopeValue.toLowerCase().includes(q))
    );
  }, [entries, search]);

  const tabOptions = TABS.map((t) => ({
    ...t,
    count: t.value === 'item' ? list.items.length : list.weapons.length
  }));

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
          <Aurora />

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
              <div className="flex items-center gap-3.5">
                <motion.div
                  initial={{ scale: 0.6, opacity: 0, rotate: -12 }}
                  animate={{ scale: 1, opacity: 1, rotate: 0 }}
                  transition={spring}
                  className="relative w-11 h-11 rounded-nex bg-gradient-accent flex items-center justify-center shadow-glow-accent"
                >
                  <FiShield className="w-[22px] h-[22px] text-accent-fg" strokeWidth={2.25} />
                </motion.div>
                <div>
                  <h1 className="text-[16px] font-bold tracking-tight text-nex-bright leading-none">
                    Item Whitelist
                  </h1>
                  <p className="text-[11.5px] text-nex-muted mt-1.5 flex items-center gap-1.5">
                    <span className="inline-flex w-1.5 h-1.5 rounded-full bg-nex-success animate-glow-pulse" />
                    ox_inventory · live
                  </p>
                </div>
              </div>
              <motion.button
                whileHover={{ rotate: 90 }}
                whileTap={{ scale: 0.9 }}
                transition={spring}
                onClick={close}
                className="nex-btn-ghost p-2"
                title="Close (Esc)"
              >
                <FiX className="w-5 h-5" />
              </motion.button>
            </div>

            {/* Tabs */}
            <div className="px-6 pt-5 pb-3">
              <Segmented options={tabOptions} value={tab} onChange={switchTab} layoutGroup="tab" />
            </div>

            {/* Search */}
            <div className="px-6 pb-3">
              <div className="relative">
                <FiSearch
                  className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-nex-muted pointer-events-none"
                  strokeWidth={2.25}
                />
                <input
                  type="text"
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                  placeholder={`Search ${tab === 'item' ? 'items' : 'weapons'}…`}
                  className="nex-input pl-10"
                />
              </div>
            </div>

            {/* List */}
            <div className="flex-1 min-h-[240px] max-h-[44vh] overflow-y-auto overflow-x-hidden px-4 pb-2">
              <AnimatePresence mode="wait" custom={dir} initial={false}>
                <motion.div
                  key={tab}
                  custom={dir}
                  variants={slideVariants}
                  initial="hidden"
                  animate="show"
                  exit="exit"
                >
                  {loading ? (
                    <Spinner />
                  ) : filtered.length === 0 ? (
                    <EmptyState label={tab === 'item' ? 'items' : 'weapons'} searching={!!search} />
                  ) : (
                    <div className="space-y-0.5 py-1">
                      <AnimatePresence initial={false}>
                        {filtered.map((entry, i) => (
                          <Row
                            key={entry.id}
                            entry={entry}
                            type={tab}
                            index={i}
                            onRemove={askRemove}
                            busy={busy}
                          />
                        ))}
                      </AnimatePresence>
                    </div>
                  )}
                </motion.div>
              </AnimatePresence>
            </div>

            {/* Composer */}
            <AddBar
              type={tab}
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
