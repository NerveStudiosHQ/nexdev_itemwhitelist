import { motion } from 'framer-motion';

// Living backdrop behind the panel. The game world shows through a soft
// vignette, while two large blurred accent blobs drift slowly to give the menu
// a subtle sense of life. Purely decorative — never intercepts pointer events.
export function Aurora() {
  return (
    <div className="absolute inset-0 overflow-hidden pointer-events-none">
      {/* Vignette — darkens the edges so focus lands on the centered panel. */}
      <div
        className="absolute inset-0"
        style={{
          background:
            'radial-gradient(ellipse 78% 78% at 50% 46%, transparent 38%, rgba(0,0,0,0.42) 78%, rgba(0,0,0,0.66) 100%)'
        }}
      />

      {/* Drifting accent glows. */}
      <motion.div
        className="nex-glow"
        style={{ width: 460, height: 460, left: '12%', top: '8%' }}
        animate={{ x: [0, 60, -20, 0], y: [0, -30, 40, 0], opacity: [0.1, 0.18, 0.12, 0.1] }}
        transition={{ duration: 26, repeat: Infinity, ease: 'easeInOut' }}
      />
      <motion.div
        className="nex-glow"
        style={{ width: 520, height: 520, right: '8%', bottom: '6%' }}
        animate={{ x: [0, -50, 30, 0], y: [0, 30, -30, 0], opacity: [0.08, 0.16, 0.1, 0.08] }}
        transition={{ duration: 32, repeat: Infinity, ease: 'easeInOut' }}
      />
    </div>
  );
}
