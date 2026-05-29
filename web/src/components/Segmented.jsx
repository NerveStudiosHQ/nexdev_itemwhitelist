import { motion } from 'framer-motion';
import { useCountUp, pill } from '../utils/motion';

function Badge({ count, active }) {
  const value = useCountUp(count);
  return (
    <span
      className={`ml-1 text-[10px] font-bold tabular-nums px-1.5 py-0.5 rounded-full transition-colors duration-150 ${
        active ? 'bg-accent-fg/15 text-accent-fg' : 'bg-white/10 text-nex-subtle'
      }`}
    >
      {value}
    </span>
  );
}

// Segmented control with a shared-layout sliding "active pill". `layoutGroup`
// must be unique per instance so two segmented controls on screen don't fight
// over the same animated pill.
export function Segmented({ options, value, onChange, layoutGroup }) {
  return (
    <div className="nex-segment">
      {options.map(({ value: v, label, icon: Icon, count }) => {
        const active = value === v;
        return (
          <button
            key={v}
            type="button"
            onClick={() => onChange(v)}
            className={`relative flex-1 flex items-center justify-center gap-2 px-3 py-2 rounded-nex-sm text-[13px] font-semibold tracking-tight transition-colors duration-150 ${
              active ? 'text-accent-fg' : 'text-nex-muted hover:text-nex-bright'
            }`}
          >
            {active && (
              <motion.span
                layoutId={`seg-${layoutGroup}`}
                transition={pill}
                className="absolute inset-0 rounded-nex-sm bg-gradient-accent"
                style={{ boxShadow: '0 6px 18px -6px rgb(var(--nex-accent-rgb) / 0.55), inset 0 1px 0 rgba(255,255,255,0.4)' }}
              />
            )}
            <span className="relative z-10 flex items-center gap-2">
              {Icon && <Icon className="w-4 h-4" strokeWidth={2.25} />}
              {label}
              {typeof count === 'number' && <Badge count={count} active={active} />}
            </span>
          </button>
        );
      })}
    </div>
  );
}
