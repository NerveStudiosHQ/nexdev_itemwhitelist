import { motion } from 'framer-motion';
import { useCountUp, pill } from '../utils/motion';

function Badge({ count, active }) {
  const value = useCountUp(count);
  return (
    <span
      className={`ml-1 text-[11px] font-bold tabular-nums px-1.5 py-0.5 rounded-full border transition-colors duration-150 ${
        active ? 'bg-[#2c2e33] border-[#373a40] text-white' : 'bg-[#25262b] border-[#373a40] text-zinc-400'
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
    <div className="flex gap-1 p-1 rounded-ox bg-[#1a1b1e] border border-[#2c2e33]">
      {options.map(({ value: v, label, icon: Icon, count }) => {
        const active = value === v;
        return (
          <button
            key={v}
            type="button"
            onClick={() => onChange(v)}
            className={`relative flex-1 flex items-center justify-center gap-2 px-3 py-2 rounded-ox-sm text-[14px] font-semibold tracking-tight transition-colors duration-150 ${
              active ? 'text-white' : 'text-zinc-400 hover:text-zinc-200'
            }`}
          >
            {active && (
              <motion.span
                layoutId={`seg-${layoutGroup}`}
                transition={pill}
                className="absolute inset-0 rounded-ox-sm bg-[#25262b] border border-[#373a40]"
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
