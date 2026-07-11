import { FiBriefcase, FiUser } from 'react-icons/fi';
import { FaDiscord } from 'react-icons/fa';
import { t } from '../utils/i18n';

const MAP = {
  job: { Icon: FiBriefcase, fallbackKey: 'ui.noun_job' },
  identifier: { Icon: FiUser, fallbackKey: 'ui.noun_player' },
  discord: { Icon: FaDiscord, fallbackKey: 'ui.noun_discord' }
};

// Small pill showing who an entry is scoped to (a job, a specific player
// identifier, or a Discord role). Raw IDs / identifiers get a monospace,
// truncated treatment; discord entries prefer the resolved role name.
export function ScopeBadge({ entry }) {
  const config = MAP[entry.scope];
  if (!config) return null;
  const { Icon, fallbackKey } = config;
  const label = entry.scopeDisplay || entry.scopeValue || t(fallbackKey);
  const mono = entry.scope === 'identifier' || (entry.scope === 'discord' && /^\d+$/.test(label));

  return (
    <span
      className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold border border-nex-border bg-white/[0.06] text-nex-subtle"
      title={mono || entry.scope === 'discord' ? entry.scopeValue : undefined}
    >
      <Icon className="w-3 h-3 text-nex-accent" strokeWidth={2.5} />
      <span className={mono ? 'font-mono max-w-[140px] truncate tracking-tight' : ''}>{label}</span>
    </span>
  );
}
