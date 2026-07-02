import { AnimatePresence, motion } from 'framer-motion';
import { FiBriefcase, FiUser, FiPlus } from 'react-icons/fi';
import { FaDiscord } from 'react-icons/fa';
import { Segmented } from './Segmented';
import { spring } from '../utils/motion';

export const SCOPES = [
  { value: 'job', label: 'Job', icon: FiBriefcase, hint: 'Only members of this job can have / trade / use it.' },
  { value: 'identifier', label: 'Player', icon: FiUser, hint: 'Only this player (by server ID or identifier) can have it.' },
  { value: 'discord', label: 'Discord', icon: FaDiscord, hint: 'Only members with this Discord role can have / trade / use it.' }
];

const SCOPE_PLACEHOLDERS = {
  job: 'Job name (e.g. police)',
  identifier: 'Player server ID (e.g. 12) or identifier',
  discord: 'Discord role ID or exact role name (e.g. Donator)'
};

// The composer at the bottom of the panel: choose a scope, fill in the target
// and the entry name, then add. Type (item vs weapon) is auto-detected from the
// name (anything starting with WEAPON_ is treated as a weapon). Fully controlled by App.
export function AddBar({
  scope, onScope, scopeValue, onScopeValue,
  draft, onDraft, busy, onAdd, inputRef
}) {
  const hint = SCOPES.find((s) => s.value === scope)?.hint;
  const canAdd = !busy && draft.trim() && scopeValue.trim();

  return (
    <div className="px-6 py-4 border-t border-nex-border bg-black/25 space-y-2.5">
      <Segmented
        options={SCOPES}
        value={scope}
        onChange={onScope}
        layoutGroup="scope"
      />

      <input
        type="text"
        value={scopeValue}
        onChange={(e) => onScopeValue(e.target.value)}
        onKeyDown={(e) => e.key === 'Enter' && onAdd()}
        placeholder={SCOPE_PLACEHOLDERS[scope]}
        className="nex-input nex-input-mono"
      />

      <div className="flex gap-2">
        <input
          ref={inputRef}
          type="text"
          value={draft}
          onChange={(e) => onDraft(e.target.value)}
          onKeyDown={(e) => e.key === 'Enter' && onAdd()}
          placeholder="item_name or WEAPON_NAME (e.g. radio, WEAPON_PISTOL)"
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
          Add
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
            {hint}
          </motion.div>
        </AnimatePresence>
      </div>
    </div>
  );
}
