import { memo, useState, useEffect } from 'react';
import { FiShield, FiCrosshair } from 'react-icons/fi';

// ox_inventory ships item sprites as .png by default, but plenty of servers
// convert their image folder to .webp — try each extension in order before
// falling back to a glyph.
const EXTENSIONS = ['png', 'webp'];

// Pulls the item/weapon sprite straight from ox_inventory's web images.
// memo'd because it's mounted once per row and once per catalog card — without
// it, every keystroke re-rendered every sprite in the list.
export const ItemImage = memo(function ItemImage({ name, type }) {
  const [extIndex, setExtIndex] = useState(0);
  useEffect(() => setExtIndex(0), [name]);

  const failed = extIndex >= EXTENSIONS.length;
  const src = `nui://ox_inventory/web/images/${(name || '').toLowerCase()}.${EXTENSIONS[extIndex]}`;
  const Fallback = type === 'weapon' ? FiCrosshair : FiShield;

  return (
    <div className="w-10 h-10 rounded-ox bg-[#1a1b1e] border border-[#2c2e33] flex items-center justify-center text-zinc-500 shrink-0 overflow-hidden">
      {failed ? (
        <Fallback className="w-4 h-4" strokeWidth={2.25} />
      ) : (
        <img
          src={src}
          alt={name}
          onError={() => setExtIndex((i) => i + 1)}
          draggable={false}
          className="w-7 h-7 object-contain select-none pointer-events-none"
        />
      )}
    </div>
  );
});
