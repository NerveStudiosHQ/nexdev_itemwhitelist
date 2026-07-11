import { AnimatePresence, motion } from 'framer-motion';
import { FiBriefcase, FiUser, FiPlus } from 'react-icons/fi';
import { FaDiscord } from 'react-icons/fa';
import { Segmented } from './Segmented';
import { spring } from '../utils/motion';
import { t } from '../utils/i18n';

export const SCOPES = [
  { value: 'job', labelKey: 'ui.scope_job', icon: FiBriefcase, hintKey: 'ui.hint_job', phKey: 'ui.ph_job' },
  { value: 'identifier', labelKey: 'ui.scope_player', icon: FiUser, hintKey: 'ui.hint_player', phKey: 'ui.ph_player' },
  { value: 'discord', labelKey: 'ui.scope_discord', icon: FaDiscord, hintKey: 'ui.hint_discord', phKey: 'ui.ph_discord' }
];

// The composer at the bottom of the panel: choose a scope, fill in the target
// and the entry name, then add. Type (item vs weapon) is auto-detected from the
// name (anything starting with WEAPON_ is treated as a weapon). Fully controlled by App.
export function AddBar({
  scope, onScope, scopeValue, onScopeValue,
  draft, onDraft, busy, onAdd, inputRef
}) {
  const active = SCOPES.find((s) => s.value === scope);
  const canAdd = !busy && draft.trim() && scopeValue.trim();

  return (
    <div className="px-6 py-4 border-t border-nex-border bg-black/25 space-y-2.5">
      <Segmented
        options={SCOPES.map((s) => ({ ...s, label: t(s.labelKey) }))}
        value={scope}
        onChange={onScope}
        layoutGroup="scope"
      />

      <input
        type="text"
        value={scopeValue}
        onChange={(e) => onScopeValue(e.target.value)}
        onKeyDown={(e) => e.key === 'Enter' && onAdd()}
        placeholder={active ? t(active.phKey) : ''}
        className="nex-input nex-input-mono"
      />

      <div className="flex gap-2">
        <input
          ref={inputRef}
          type="text"
          value={draft}
          onChange={(e) => onDraft(e.target.value)}
          onKeyDown={(e) => e.key === 'Enter' && onAdd()}
          placeholder={t('ui.ph_name')}
          className="nex-input nex-input-mono flex-1"
        />
        <motion.button
          type="button"
          disabled={!canAdd}
          onClick={onAdd}
          whileTap={canAdd ? { scale: 0.97 } : undefined}
          className="nex-btn-primary px-5 shrink-0"
        >
          <FiPlus className="w-4 h-4" strokeWidth={2.75} />
          {t('ui.add')}
        </motion.button>
      </div>

      <div className="h-4 overflow-hidden">
        <AnimatePresence mode="wait">
          <motion.div
            key={scope}
            initial={{ opacity: 0, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -6 }}
            transition={spring}
            className="text-[12px] text-nex-muted leading-tight"
          >
            {active ? t(active.hintKey) : ''}
          </motion.div>
        </AnimatePresence>
      </div>
    </div>
  );
}
