import { motion } from 'framer-motion';
import { FiInbox } from 'react-icons/fi';
import { scaleIn } from '../utils/motion';
import { t } from '../utils/i18n';

// Shown when the list has no entries (or a search returns nothing). The glyph
// floats and glow-pulses so the empty view still feels alive.
export function EmptyState({ searching }) {
  return (
    <motion.div
      variants={scaleIn}
      initial="hidden"
      animate="show"
      className="flex flex-col items-center justify-center py-16 text-center"
    >
      <div className="relative mb-4">
        <span
          className="absolute inset-0 rounded-2xl animate-glow-pulse"
          style={{ background: 'radial-gradient(circle, rgb(var(--nex-accent-rgb) / 0.30), transparent 70%)', filter: 'blur(12px)' }}
        />
        <div className="relative w-14 h-14 rounded-2xl bg-nex-accent-dim border border-nex-border-light flex items-center justify-center animate-float">
          <FiInbox className="w-6 h-6 text-nex-accent" strokeWidth={1.75} />
        </div>
      </div>
      <div className="text-[14px] font-semibold text-nex-bright">
        {searching ? t('ui.no_matches') : t('ui.empty_title')}
      </div>
      <div className="text-[12px] text-nex-muted mt-1">
        {searching ? t('ui.no_matches_hint') : t('ui.empty_hint')}
      </div>
    </motion.div>
  );
}
