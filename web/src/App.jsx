import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { AnimatePresence, m } from 'framer-motion';
import { FiGrid, FiList, FiSearch, FiShield, FiX } from 'react-icons/fi';

import { fetchNui } from './utils/fetchNui';
import { useNuiEvent } from './utils/useNuiEvent';
import { isEnvBrowser } from './utils/misc';
import { applyAccent } from './utils/theme';
import { t, setLocales } from './utils/i18n';

import { Row } from './components/Row';
import { EmptyState } from './components/EmptyState';
import { Spinner } from './components/Spinner';
import { AddBar } from './components/AddBar';
import { Catalog } from './components/Catalog';
import { ConfirmModal } from './components/ConfirmModal';
import { Toast } from './components/Toast';
import { Segmented } from './components/Segmented';

// Browser dev mocks so `bun run dev` shows a populated panel.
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

const MOCK_CATALOG = [
  { name: 'bandage', label: 'Bandage', type: 'item' },
  { name: 'handcuffs', label: 'Handcuffs', type: 'item' },
  { name: 'lockpick', label: 'Lockpick', type: 'item' },
  { name: 'radio', label: 'Radio', type: 'item' },
  { name: 'vip_crate', label: 'VIP Crate', type: 'item' },
  { name: 'WEAPON_CARBINERIFLE', label: 'Carbine Rifle', type: 'weapon' },
  { name: 'WEAPON_KNIFE', label: 'Knife', type: 'weapon' },
  { name: 'WEAPON_PISTOL', label: 'Pistol', type: 'weapon' }
];

// Same render cap the catalog uses, for the same reason: a server with several
// hundred whitelist entries would otherwise mount several hundred rows (each
// with its own sprite) on open. Search narrows it instantly and the hidden
// count is shown, so nothing is silently swallowed.
const LIST_LIMIT = 80;

export default function App() {
  const dev = isEnvBrowser();
  const [open, setOpen] = useState(dev);
  const [tab, setTab] = useState('list');

  const [list, setList] = useState(dev ? MOCK : { items: [], weapons: [] });
  const [loading, setLoading] = useState(!dev);
  const [busy, setBusy] = useState(false);

  const [catalog, setCatalog] = useState(dev ? MOCK_CATALOG : []);
  const [catalogLoading, setCatalogLoading] = useState(!dev);
  const [selected, setSelected] = useState(null);

  const [search, setSearch] = useState('');
  const [catalogSearch, setCatalogSearch] = useState('');
  const [scope, setScope] = useState('job');
  const [scopeValue, setScopeValue] = useState('');

  const [toast, setToast] = useState(null);
  const [confirm, setConfirm] = useState(null);
  const inputRef = useRef(null);

  // Stable identities all the way down to Row/CatalogCard — an unstable
  // callback prop defeats their React.memo and re-renders the whole list on
  // every keystroke.
  const showToast = useCallback(
    (tone, message) => setToast({ tone, message, id: Date.now() }),
    []
  );

  const refresh = useCallback(async () => {
    const res = await fetchNui('getList');
    if (res && !res.error) {
      setList({ items: res.items || [], weapons: res.weapons || [] });
    }
  }, []);

  const loadCatalog = useCallback(async () => {
    setCatalogLoading(true);
    const res = await fetchNui('getCatalog');
    setCatalog(res && Array.isArray(res.items) ? res.items : []);
    setCatalogLoading(false);
  }, []);

  // ── NUI lifecycle ─────────────────────────────────────────
  useNuiEvent('open', async (data) => {
    applyAccent(data?.accent);
    setLocales(data?.locales);
    setTab('list');
    setSearch('');
    setCatalogSearch('');
    setSelected(null);
    setScope('job');
    setScopeValue('');
    setConfirm(null);
    setOpen(true);
    setLoading(true);
    await Promise.all([refresh(), loadCatalog()]);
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
    if (busy) return;
    // The item can only come from the catalog picker — nothing free-typed —
    // and the server re-validates the name against ox_inventory regardless.
    if (!selected) {
      showToast('error', t('ui.err_no_item'));
      return;
    }
    if (!scopeValue.trim()) {
      showToast(
        'error',
        t(scope === 'job' ? 'ui.err_job' : scope === 'discord' ? 'ui.err_discord' : 'ui.err_player')
      );
      return;
    }
    setBusy(true);
    const res = await fetchNui('addEntry', {
      type: selected.type,
      name: selected.name,
      scope,
      scopeValue: scopeValue.trim()
    });
    setBusy(false);
    if (res?.ok) {
      // Back to the menu's default state: whitelist tab, nothing selected,
      // composer cleared — the fresh entry is immediately visible in the list.
      setSelected(null);
      setScopeValue('');
      setScope('job');
      setCatalogSearch('');
      setSearch('');
      setTab('list');
      await refresh();
      showToast('success', res.message || t('ui.added'));
    } else {
      showToast('error', res?.message || t('ui.add_failed'));
    }
  };

  const doRemove = useCallback(async (entry) => {
    setBusy(true);
    const res = await fetchNui('removeEntry', { id: entry.id });
    setBusy(false);
    if (res?.ok) {
      await refresh();
      showToast('success', res.message || t('ui.removed'));
    } else {
      showToast('error', res?.message || t('ui.remove_failed'));
    }
  }, [refresh, showToast]);

  const askRemove = useCallback((entry) => {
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
  }, [doRemove]);

  const handleSelect = useCallback((it) => {
    setSelected(it);
    if (it) inputRef.current?.focus();
  }, []);

  // ── Derived ───────────────────────────────────────────────
  const catalogByName = useMemo(() => {
    const m = new Map();
    for (const it of catalog) m.set(it.name.toLowerCase(), it);
    return m;
  }, [catalog]);

  const entries = useMemo(() => {
    // Server rows carry the ox_inventory label; the loaded catalog fills any
    // gaps so the list always shows label + spawncode when one exists.
    const withLabel = (e, type) => ({
      ...e,
      type,
      label: e.label || catalogByName.get(e.name.toLowerCase())?.label
    });
    const items = (list.items || []).map((e) => withLabel(e, 'item'));
    const weapons = (list.weapons || []).map((e) => withLabel(e, 'weapon'));
    return [...items, ...weapons].sort((a, b) => a.name.localeCompare(b.name));
  }, [list, catalogByName]);

  const filtered = useMemo(() => {
    if (!search) return entries;
    const q = search.toLowerCase();
    return entries.filter(
      (e) =>
        e.name.toLowerCase().includes(q) ||
        (e.label && e.label.toLowerCase().includes(q)) ||
        (e.scopeValue && e.scopeValue.toLowerCase().includes(q)) ||
        (e.scopeDisplay && e.scopeDisplay.toLowerCase().includes(q))
    );
  }, [entries, search]);

  const visible = useMemo(() => filtered.slice(0, LIST_LIMIT), [filtered]);
  const hiddenCount = filtered.length - visible.length;

  // How many whitelist entries each item name currently has — drives the
  // green "already whitelisted" badges in the catalog.
  const entryCounts = useMemo(() => {
    const map = new Map();
    for (const e of entries) {
      const key = e.name.toLowerCase();
      map.set(key, (map.get(key) || 0) + 1);
    }
    return map;
  }, [entries]);

  return (
    <AnimatePresence>
      {open && (
        <m.div
          key="overlay"
          className="absolute inset-0 flex items-center justify-center bg-black/75"
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          transition={{ duration: 0.2, ease: 'easeOut' }}
        >
          {/* Panel — fixed size on purpose: the frame never resizes when you
              switch tabs or filter the list, only the scroll area inside it. */}
          <m.div
            className="ox-panel relative w-[min(880px,94vw)] h-[min(760px,92vh)] flex flex-col overflow-hidden"
            initial={{ opacity: 0, scale: 0.96, y: 14 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.97, y: 8, transition: { duration: 0.18, ease: 'easeIn' } }}
            transition={{ type: 'spring', stiffness: 320, damping: 30, mass: 0.9 }}
          >
            {/* Header band */}
            <div className="flex items-center gap-3.5 px-5 py-4 border-b border-[#2c2e33] bg-[#141517] rounded-t-[12px] shrink-0">
              <div className="w-12 h-12 rounded-ox bg-[#25262b] border border-[#373a40] flex items-center justify-center text-white shrink-0">
                <FiShield className="w-5 h-5" />
              </div>
              <div className="min-w-0 flex-1">
                <h1 className="text-[19px] font-bold text-white leading-tight truncate">
                  {t('ui.title')}
                </h1>
                <p className="text-[13px] text-zinc-400 mt-0.5 font-medium flex items-center gap-1.5">
                  <span className="inline-flex w-1.5 h-1.5 rounded-full bg-[#4ade80] animate-pulse" />
                  {t('ui.subtitle')}
                </p>
              </div>
              <button
                onClick={close}
                className="w-11 h-11 rounded-ox border border-[#373a40] bg-[#25262b] hover:bg-[#2c2e33] hover:border-[#5c5f66] flex items-center justify-center text-zinc-300 hover:text-white active:scale-90 transition-all duration-150 shrink-0"
                title={t('ui.close_hint')}
              >
                <FiX className="w-4 h-4" />
              </button>
            </div>

            {/* Tabs */}
            <div className="px-5 py-3 border-b border-[#2c2e33] shrink-0">
              <Segmented
                options={[
                  { value: 'list', label: t('ui.tab_whitelist'), icon: FiList, count: entries.length },
                  { value: 'catalog', label: t('ui.tab_catalog'), icon: FiGrid, count: catalog.length }
                ]}
                value={tab}
                onChange={setTab}
              />
            </div>

            {tab === 'list' ? (
              <>
                {/* Whitelist search */}
                <div className="px-5 py-4 border-b border-[#2c2e33] flex items-center gap-2.5">
                  <div className="relative flex-1">
                    <FiSearch
                      className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-zinc-400 pointer-events-none"
                      strokeWidth={2.25}
                    />
                    <input
                      type="text"
                      value={search}
                      onChange={(e) => setSearch(e.target.value)}
                      placeholder={t('ui.search_placeholder')}
                      className="ox-input pl-11"
                    />
                  </div>
                  <span className="h-11 px-3.5 rounded-ox bg-[#25262b] border border-[#373a40] flex items-center text-[13px] font-semibold text-zinc-300 tabular-nums shrink-0">
                    {filtered.length} / {entries.length}
                  </span>
                </div>

                {/* Entries */}
                <div className="flex-1 min-h-0 overflow-y-auto overflow-x-hidden px-4 py-3 scrollbar-hide">
                  {loading ? (
                    <Spinner />
                  ) : filtered.length === 0 ? (
                    <EmptyState searching={!!search} />
                  ) : (
                    <>
                      <div className="space-y-2">
                        <AnimatePresence initial={false}>
                          {visible.map((entry, i) => (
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
                      {hiddenCount > 0 && (
                        <div className="py-3 text-center text-[13px] text-zinc-500 tabular-nums">
                          {t('ui.more_results', hiddenCount)}
                        </div>
                      )}
                    </>
                  )}
                </div>
              </>
            ) : (
              <>
                <Catalog
                  items={catalog}
                  loading={catalogLoading}
                  entryCounts={entryCounts}
                  selected={selected}
                  onSelect={handleSelect}
                  search={catalogSearch}
                  onSearch={setCatalogSearch}
                />
                <AddBar
                  selected={selected}
                  onClearSelected={() => setSelected(null)}
                  scope={scope}
                  onScope={setScope}
                  scopeValue={scopeValue}
                  onScopeValue={setScopeValue}
                  busy={busy}
                  onAdd={handleAdd}
                  inputRef={inputRef}
                />
              </>
            )}
          </m.div>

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
        </m.div>
      )}
    </AnimatePresence>
  );
}
