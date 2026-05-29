import { FiBriefcase, FiUser } from 'react-icons/fi';

const MAP = {
  job: { Icon: FiBriefcase, fallback: 'job' },
  identifier: { Icon: FiUser, fallback: 'player' }
};

// Small pill showing who an entry is scoped to (a job, or a specific player
// identifier). Identifier values get a monospace, truncated treatment.
export function ScopeBadge({ entry }) {
  const config = MAP[entry.scope];
  if (!config) return null;
  const { Icon, fallback } = config;
  const label = entry.scopeValue || fallback;
  const mono = entry.scope === 'identifier';

  return (
    <span
      className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold border border-nex-border bg-white/[0.06] text-nex-subtle"
      title={mono ? entry.scopeValue : undefined}
    >
      <Icon className="w-3 h-3 text-nex-accent" strokeWidth={2.5} />
      <span className={mono ? 'font-mono max-w-[140px] truncate tracking-tight' : ''}>{label}</span>
    </span>
  );
}
