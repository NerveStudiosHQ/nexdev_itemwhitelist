import { memo, useMemo } from 'react';
import { FiSearch, FiCheck, FiInbox } from 'react-icons/fi';
import { ItemImage } from './ItemImage';
import { Spinner } from './Spinner';
import { t } from '../utils/i18n';

// Render cap: with 1000+ registered items we only mount the first slice of
// the current filter and tell the admin how many more are hidden — cheap,
// no virtualization needed, and search narrows it instantly.
const SHOW_LIMIT = 60;

export function TypeChip({ type }) {
  return (
    <span className="inline-flex items-center rounded-ox-sm bg-[#1a1b1e] border border-[#2c2e33] px-1.5 py-0.5 text-[11px] font-semibold text-zinc-400 shrink-0">
      {type === 'weapon' ? t('ui.type_weapon') : t('ui.type_item')}
    </span>
  );
}

// Each card was a <motion.button> with staggered variants — 60 independent
// animation drivers spun up on open and churned on every search keystroke.
// They're plain buttons now: the grid does one CSS fade as a whole, and memo
// means typing in the search box only re-renders cards that actually changed.
const CatalogCard = memo(function CatalogCard({ item, active, count, onSelect }) {
  return (
    <button
      type="button"
      onClick={() => onSelect(active ? null : item)}
      className={`flex items-center gap-3 px-3 py-2.5 rounded-ox border text-left transition-colors duration-150 ${
        active
          ? 'bg-[#2c2e33] border-[#5c5f66]'
          : 'bg-[#25262b] border-[#373a40] hover:bg-[#2c2e33] hover:border-[#5c5f66]'
      }`}
    >
      <ItemImage name={item.name} type={item.type} />
      <div className="min-w-0 flex-1">
        <div className="text-[14px] font-semibold text-white truncate">{item.label}</div>
        <div className="text-[12px] text-zinc-400 truncate">{item.name}</div>
      </div>
      <div className="flex items-center gap-1.5 shrink-0">
        {count > 0 && (
          <span
            className="inline-flex items-center gap-1 rounded-full border border-emerald-500/30 bg-emerald-500/10 px-2 py-0.5 text-[11px] font-semibold text-emerald-300 tabular-nums"
            title={t('ui.badge_whitelisted')}
          >
            {count}
          </span>
        )}
        {active ? (
          <FiCheck className="w-4 h-4 text-white" strokeWidth={2.5} />
        ) : (
          <TypeChip type={item.type} />
        )}
      </div>
    </button>
  );
});

// Browsable, searchable mirror of ox_inventory's item registry. Clicking a
// card selects it into the composer below — free-typed names are gone, so
// only real items can even be submitted (the server re-validates anyway).
export function Catalog({ items, loading, entryCounts, selected, onSelect, search, onSearch }) {
  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    if (!q) return items;
    return items.filter(
      (it) => it.name.toLowerCase().includes(q) || (it.label || '').toLowerCase().includes(q)
    );
  }, [items, search]);

  const visible = filtered.slice(0, SHOW_LIMIT);
  const hidden = filtered.length - visible.length;

  return (
    <>
      {/* Search */}
      <div className="px-5 py-4 border-b border-[#2c2e33] flex items-center gap-2.5">
        <div className="relative flex-1">
          <FiSearch
            className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-zinc-400 pointer-events-none"
            strokeWidth={2.25}
          />
          <input
            type="text"
            value={search}
            onChange={(e) => onSearch(e.target.value)}
            placeholder={t('ui.search_catalog')}
            className="ox-input pl-11"
          />
        </div>
        <span className="h-11 px-3.5 rounded-ox bg-[#25262b] border border-[#373a40] flex items-center text-[13px] font-semibold text-zinc-300 tabular-nums shrink-0">
          {filtered.length} / {items.length}
        </span>
      </div>

      {/* Grid */}
      <div className="flex-1 min-h-0 overflow-y-auto overflow-x-hidden px-4 py-3 scrollbar-hide">
        {loading ? (
          <Spinner />
        ) : filtered.length === 0 ? (
          <div className="min-h-full flex flex-col items-center justify-center py-14 text-center">
            <div className="w-16 h-16 rounded-full border border-[#373a40] bg-[#25262b] flex items-center justify-center text-zinc-600 mb-4">
              <FiInbox className="w-7 h-7" strokeWidth={1.75} />
            </div>
            <div className="text-[15px] font-medium text-zinc-400">{t('ui.catalog_empty')}</div>
            <div className="text-[13px] text-zinc-500 mt-1">{t('ui.catalog_empty_hint')}</div>
          </div>
        ) : (
          <>
            <div className="grid grid-cols-2 gap-2 animate-fade-in">
              {visible.map((it) => (
                <CatalogCard
                  key={it.name}
                  item={it}
                  active={selected?.name === it.name}
                  count={entryCounts.get(it.name.toLowerCase()) || 0}
                  onSelect={onSelect}
                />
              ))}
            </div>
            {hidden > 0 && (
              <div className="py-3 text-center text-[13px] text-zinc-500 tabular-nums">
                {t('ui.more_results', hidden)}
              </div>
            )}
          </>
        )}
      </div>
    </>
  );
}
