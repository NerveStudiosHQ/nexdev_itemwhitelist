// Shared motion presets. Deliberately tiny: anything that can be expressed as
// a CSS transition/keyframe lives in index.css or tailwind.config.js instead,
// because FiveM's CEF composites those on the GPU without a JS frame loop.
// Only genuinely stateful animation (mount/exit under AnimatePresence) goes
// through framer-motion.

export const EASE = [0.16, 1, 0.3, 1];

export const spring = { type: 'spring', stiffness: 420, damping: 32, mass: 0.7 };

// Whitelist entry mount/exit. Transform + opacity only — both composited, so a
// long list animates without layout or paint work. The stagger is capped low so
// a filtered list finishes settling fast instead of trickling in.
export const rowVariants = {
  hidden: { opacity: 0, y: 8 },
  show: (i = 0) => ({
    opacity: 1,
    y: 0,
    transition: { duration: 0.22, ease: EASE, delay: Math.min(i, 8) * 0.02 }
  }),
  exit: { opacity: 0, x: 20, transition: { duration: 0.15, ease: 'easeIn' } }
};
