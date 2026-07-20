import { AnimatePresence, motion } from 'framer-motion';
import { FiBriefcase, FiUser, FiPlus, FiX } from 'react-icons/fi';
import { FaDiscord } from 'react-icons/fa';
import { Segmented } from './Segmented';
import { ItemImage } from './ItemImage';
import { TypeChip } from './Catalog';
import { spring } from '../utils/motion';
import { t } from '../utils/i18n';

export const SCOPES = [
  { value: 'job', labelKey: 'ui.scope_job', icon: FiBriefcase, hintKey: 'ui.hint_job', phKey: 'ui.ph_job' },
  { value: 'identifier', labelKey: 'ui.scope_player', icon: FiUser, hintKey: 'ui.hint_player', phKey: 'ui.ph_player' },
  { value: 'discord', labelKey: 'ui.scope_discord', icon: FaDiscord, hintKey: 'ui.hint_discord', phKey: 'ui.ph_discord' }
];

// The composer at the bottom of the catalog tab. The item is no longer free
// text — it comes from the catalog picker above, so only names that actually
// exist in ox_inventory can be submitted (the server validates again anyway).
export function AddBar({
  selected, onClearSelected,
  scope, onScope, scopeValue, onScopeValue,
  busy, onAdd, inputRef
}) {
  const active = SCOPES.find((s) => s.value === scope);
  const canAdd = !busy && !!selected && scopeValue.trim();

  return (
    <div className="px-5 py-4 border-t border-[#2c2e33] bg-[#141517] rounded-b-[12px] space-y-3 shrink-0">
      {/* Selected item */}
      {selected ? (
        <div className="flex items-center gap-3 rounded-ox bg-[#25262b] border border-[#373a40] px-3 py-2">
          <ItemImage name={selected.name} type={selected.type} />
          <div className="min-w-0 flex-1">
            <div className="text-[14px] font-semibold text-white truncate">{selected.label}</div>
            <div className="text-[12px] text-zinc-400 truncate">{selected.name}</div>
          </div>
          <TypeChip type={selected.type} />
          <button
            type="button"
            onClick={onClearSelected}
            className="w-8 h-8 rounded-ox-sm border border-[#2c2e33] bg-[#1a1b1e] flex items-center justify-center text-zinc-400 hover:text-white hover:border-[#5c5f66] transition-colors shrink-0"
            title={t('ui.cancel')}
          >
            <FiX className="w-3.5 h-3.5" />
          </button>
        </div>
      ) : (
        <div className="h-[52px] rounded-ox border border-dashed border-[#373a40] flex items-center justify-center text-[13px] font-medium text-zinc-500">
          {t('ui.select_item')}
        </div>
      )}

      <Segmented
        options={SCOPES.map((s) => ({ ...s, label: t(s.labelKey) }))}
        value={scope}
        onChange={onScope}
        layoutGroup="scope"
      />

      <div className="flex gap-2.5">
        <input
          ref={inputRef}
          type="text"
          value={scopeValue}
          onChange={(e) => onScopeValue(e.target.value)}
          onKeyDown={(e) => e.key === 'Enter' && onAdd()}
          placeholder={active ? t(active.phKey) : ''}
          className="ox-input flex-1"
        />
        <motion.button
          type="button"
          disabled={!canAdd}
          onClick={onAdd}
          whileTap={canAdd ? { scale: 0.97 } : undefined}
          className="ox-btn-primary px-5 shrink-0"
        >
          <FiPlus className="w-4 h-4" strokeWidth={2.75} />
          {t('ui.add')}
        </motion.button>
      </div>

      <div className="h-5 overflow-hidden">
        <AnimatePresence mode="wait">
          <motion.div
            key={scope}
            initial={{ opacity: 0, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -6 }}
            transition={spring}
            className="text-[13px] text-zinc-500 leading-tight"
          >
            {active ? t(active.hintKey) : ''}
          </motion.div>
        </AnimatePresence>
      </div>
    </div>
  );
}
