import { useState, useEffect } from 'react';
import { FiShield, FiCrosshair } from 'react-icons/fi';

// Pulls the item/weapon sprite straight from ox_inventory's web images. Falls
// back to a themed glyph when the image is missing (most weapons, custom items).
export function ItemImage({ name, type }) {
  const [failed, setFailed] = useState(false);
  useEffect(() => setFailed(false), [name]);

  const src = `nui://ox_inventory/web/images/${(name || '').toLowerCase()}.png`;
  const Fallback = type === 'weapon' ? FiCrosshair : FiShield;

  return (
    <div className="relative w-10 h-10 rounded-nex-sm bg-nex-elevated border border-nex-border flex items-center justify-center text-nex-muted shrink-0 overflow-hidden">
      <span
        className="absolute inset-0 opacity-0"
        style={{ background: 'radial-gradient(circle at 50% 30%, rgb(var(--nex-accent-rgb) / 0.18), transparent 70%)' }}
      />
      {failed ? (
        <Fallback className="w-4 h-4" strokeWidth={2.25} />
      ) : (
        <img
          src={src}
          alt={name}
          onError={() => setFailed(true)}
          draggable={false}
          className="w-7 h-7 object-contain select-none pointer-events-none"
        />
      )}
    </div>
  );
}
