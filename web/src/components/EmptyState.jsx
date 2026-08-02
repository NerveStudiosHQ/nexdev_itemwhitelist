import { FiInbox } from 'react-icons/fi';
import { t } from '../utils/i18n';

// Shown when the list has no entries (or a search returns nothing). One-shot
// entrance, so it's a CSS keyframe (tailwind `scale-in`) rather than a
// framer-motion variant — nothing here needs interruptible/stateful animation.
export function EmptyState({ searching }) {
  return (
    <div className="min-h-full flex flex-col items-center justify-center py-16 text-center animate-scale-in">
      <div className="w-16 h-16 rounded-full border border-[#373a40] bg-[#25262b] flex items-center justify-center text-zinc-600 mb-4">
        <FiInbox className="w-7 h-7" strokeWidth={1.75} />
      </div>
      <div className="text-[15px] font-medium text-zinc-400">
        {searching ? t('ui.no_matches') : t('ui.empty_title')}
      </div>
      <div className="text-[13px] text-zinc-500 mt-1">
        {searching ? t('ui.no_matches_hint') : t('ui.empty_hint')}
      </div>
    </div>
  );
}
