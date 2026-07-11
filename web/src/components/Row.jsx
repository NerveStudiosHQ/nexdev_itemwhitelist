import { motion } from 'framer-motion';
import { FiTrash2 } from 'react-icons/fi';
import { ItemImage } from './ItemImage';
import { ScopeBadge } from './ScopeBadge';
import { rowVariants, spring } from '../utils/motion';
import { t } from '../utils/i18n';

// One whitelist entry. Layout-animated so siblings glide into place when a row
// is removed; springs out to the right via rowVariants under <AnimatePresence>.
export function Row({ entry, type, index = 0, onRemove, busy }) {
  return (
    <motion.div
      layout
      custom={index}
      variants={rowVariants}
      initial="hidden"
      animate="show"
      exit="exit"
      whileHover={{ y: -2 }}
      transition={spring}
      className="group relative flex items-center gap-3 px-3 py-2.5 rounded-nex border border-transparent hover:border-nex-border hover:bg-white/[0.03] transition-colors duration-150"
    >
      <ItemImage name={entry.name} type={type} />

      <div className="min-w-0 flex-1">
        <div className="text-[14px] font-semibold text-nex-bright truncate font-mono tracking-tight">
          {entry.name}
        </div>
        {entry.addedBy ? (
          <div className="text-[11.5px] text-nex-muted truncate mt-0.5">
            {t('ui.added_by')} <span className="text-nex-subtle">{entry.addedBy}</span>
          </div>
        ) : null}
      </div>

      <ScopeBadge entry={entry} />

      <motion.button
        type="button"
        disabled={busy}
        onClick={() => onRemove(entry)}
        whileTap={{ scale: 0.88 }}
        className="opacity-0 group-hover:opacity-100 disabled:opacity-20 p-2 rounded-nex-sm text-nex-muted hover:text-nex-danger hover:bg-nex-danger-dim transition-all duration-150"
        title={t('ui.remove')}
      >
        <FiTrash2 className="w-4 h-4" strokeWidth={2.25} />
      </motion.button>
    </motion.div>
  );
}
