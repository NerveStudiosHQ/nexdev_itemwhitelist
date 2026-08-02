import { memo } from 'react';
import { m } from 'framer-motion';
import { FiTrash2 } from 'react-icons/fi';
import { ItemImage } from './ItemImage';
import { ScopeBadge } from './ScopeBadge';
import { rowVariants } from '../utils/motion';
import { t } from '../utils/i18n';

// One whitelist entry. Springs in and out via rowVariants under
// <AnimatePresence>.
//
// Deliberately NOT `layout`-animated: framer's layout projection measures every
// row (forced synchronous layout) on each render pass, so with a few hundred
// entries every search keystroke turned into a full-list measure storm. Siblings
// now just reflow instantly when one is removed, which is imperceptible next to
// the exit animation and costs nothing.
//
// memo'd so filtering the list only re-renders the rows whose props actually
// changed — `onRemove` is a stable useCallback in App for exactly this reason.
export const Row = memo(function Row({ entry, type, index = 0, onRemove, busy }) {
  return (
    <m.div
      custom={index}
      variants={rowVariants}
      initial="hidden"
      animate="show"
      exit="exit"
      className="ox-card ox-card-hover flex items-center gap-3 px-3.5 py-2.5"
    >
      <ItemImage name={entry.name} type={type} />

      <div className="min-w-0 flex-1">
        <div className="text-[14px] font-semibold text-white truncate">
          {entry.label || entry.name}
        </div>
        <div className="text-[12px] text-zinc-400 truncate mt-0.5">
          {entry.label && entry.label !== entry.name && (
            <span className="text-zinc-300">{entry.name}</span>
          )}
          {entry.addedBy ? (
            <>
              {entry.label && entry.label !== entry.name && ' · '}
              {t('ui.added_by')} <span className="text-zinc-200">{entry.addedBy}</span>
            </>
          ) : null}
        </div>
      </div>

      <ScopeBadge entry={entry} />

      <button
        type="button"
        disabled={busy}
        onClick={() => onRemove(entry)}
        className="w-9 h-9 rounded-ox-sm border border-[#2c2e33] bg-[#1a1b1e] flex items-center justify-center text-zinc-400 hover:text-red-300 hover:border-red-500/40 hover:bg-red-500/10 active:scale-90 disabled:opacity-30 transition-all duration-150 shrink-0"
        title={t('ui.remove')}
      >
        <FiTrash2 className="w-3.5 h-3.5" strokeWidth={2.25} />
      </button>
    </m.div>
  );
});
