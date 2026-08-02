// Segmented control with a sliding "active pill".
//
// The pill used to be a shared-layout <motion.span layoutId>, which drags in
// framer's projection engine (measure → mutate → measure on every render) just
// to slide a box sideways. Options are equal-width flex-1 children, so the same
// movement is exact arithmetic: one absolutely positioned span, one CSS
// transform transition, zero JS per frame.
//
// Geometry: container has p-1 (4px) and gap-1 (4px) between n options, so each
// option is (100% - 8px padding - (n-1)*4px gaps) / n wide, and step i sits at
// i * (own width + 4px gap).
const PAD = 4;
const GAP = 4;

function Badge({ count, active }) {
  return (
    <span
      className={`ml-1 text-[11px] font-bold tabular-nums px-1.5 py-0.5 rounded-full border transition-colors duration-150 ${
        active ? 'bg-[#2c2e33] border-[#373a40] text-white' : 'bg-[#25262b] border-[#373a40] text-zinc-400'
      }`}
    >
      {count}
    </span>
  );
}

export function Segmented({ options, value, onChange }) {
  const n = options.length;
  const index = options.findIndex((o) => o.value === value);

  return (
    <div className="relative flex gap-1 p-1 rounded-ox bg-[#1a1b1e] border border-[#2c2e33]">
      {index >= 0 && (
        <span
          aria-hidden="true"
          className="absolute top-1 bottom-1 left-1 rounded-ox-sm bg-[#25262b] border border-[#373a40] transition-transform duration-200 ease-out-expo"
          style={{
            width: `calc((100% - ${PAD * 2 + (n - 1) * GAP}px) / ${n})`,
            transform: `translateX(calc(${index} * (100% + ${GAP}px)))`
          }}
        />
      )}

      {options.map(({ value: v, label, icon: Icon, count }) => {
        const active = value === v;
        return (
          <button
            key={v}
            type="button"
            onClick={() => onChange(v)}
            className={`relative z-10 flex-1 flex items-center justify-center gap-2 px-3 py-2 rounded-ox-sm text-[14px] font-semibold tracking-tight transition-colors duration-150 ${
              active ? 'text-white' : 'text-zinc-400 hover:text-zinc-200'
            }`}
          >
            {Icon && <Icon className="w-4 h-4" strokeWidth={2.25} />}
            {label}
            {typeof count === 'number' && <Badge count={count} active={active} />}
          </button>
        );
      })}
    </div>
  );
}
