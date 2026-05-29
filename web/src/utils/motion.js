// Shared framer-motion presets + hooks so every surface animates with one
// consistent, springy vocabulary.
import { useEffect, useRef, useState } from 'react';
import { useMotionValue, useSpring } from 'framer-motion';

export const EASE = [0.16, 1, 0.3, 1];

export const spring = { type: 'spring', stiffness: 420, damping: 32, mass: 0.7 };
export const softSpring = { type: 'spring', stiffness: 260, damping: 26 };
export const snappy = { type: 'spring', stiffness: 600, damping: 30 };
// Used for the sliding "active pill" shared layout in the segmented controls.
export const pill = { type: 'spring', stiffness: 480, damping: 38, mass: 0.7 };

// Container that staggers its children in. Use initial="hidden" animate="show".
export const staggerContainer = (staggerChildren = 0.05, delayChildren = 0.04) => ({
  hidden: {},
  show: { transition: { staggerChildren, delayChildren } }
});

export const fadeUp = {
  hidden: { opacity: 0, y: 14 },
  show: { opacity: 1, y: 0, transition: { duration: 0.4, ease: EASE } }
};

export const fadeIn = {
  hidden: { opacity: 0 },
  show: { opacity: 1, transition: { duration: 0.3, ease: EASE } }
};

export const scaleIn = {
  hidden: { opacity: 0, scale: 0.96, y: 8 },
  show: { opacity: 1, scale: 1, y: 0, transition: { duration: 0.32, ease: EASE } }
};

// Row that slides + fades in and collapses out — used for whitelist entries so
// add/remove feels physical (AnimatePresence handles the exit). Pass the list
// index via `custom` to get a cascading stagger on mount without needing the
// parent to orchestrate it (which is brittle through AnimatePresence).
export const rowVariants = {
  hidden: { opacity: 0, y: 10, scale: 0.985 },
  show: (i = 0) => ({
    opacity: 1,
    y: 0,
    scale: 1,
    transition: { duration: 0.28, ease: EASE, delay: Math.min(i, 14) * 0.028 }
  }),
  exit: { opacity: 0, x: 24, scale: 0.97, transition: { duration: 0.18, ease: 'easeIn' } }
};

// Directional slide for tab/page transitions. Pass the direction via the
// `custom` prop on both AnimatePresence and the motion child so enter+exit
// always resolve against the current direction (AnimatePresence mode="wait").
export const slideVariants = {
  hidden: (dir) => ({ opacity: 0, x: 26 * dir, filter: 'blur(5px)' }),
  show: { opacity: 1, x: 0, filter: 'blur(0px)', transition: { duration: 0.34, ease: EASE } },
  exit: (dir) => ({ opacity: 0, x: -26 * dir, filter: 'blur(5px)', transition: { duration: 0.2, ease: 'easeIn' } })
};

// Smoothly counts a number up from its previous value (easeOutCubic).
export function useCountUp(target = 0, duration = 700) {
  const numeric = typeof target === 'number' ? target : Number(target);
  const isNum = !Number.isNaN(numeric);
  const [value, setValue] = useState(isNum ? numeric : 0);
  const fromRef = useRef(isNum ? numeric : 0);

  useEffect(() => {
    if (!isNum) return;
    const from = fromRef.current;
    const to = numeric;
    if (from === to) {
      setValue(to);
      return;
    }

    let raf = 0;
    const start = performance.now();
    const step = (now) => {
      const t = Math.min(1, (now - start) / duration);
      const eased = 1 - Math.pow(1 - t, 3);
      setValue(Math.round(from + (to - from) * eased));
      if (t < 1) raf = requestAnimationFrame(step);
      else fromRef.current = to;
    };
    raf = requestAnimationFrame(step);
    return () => cancelAnimationFrame(raf);
  }, [numeric, isNum, duration]);

  return isNum ? value : target;
}

// Pointer-driven 3D tilt. Spread the returned handlers on a motion element and
// apply `style` (rotateX/rotateY + perspective). `max` = max tilt in degrees.
export function useTilt(max = 6) {
  const rx = useMotionValue(0);
  const ry = useMotionValue(0);
  const rotateX = useSpring(rx, { stiffness: 300, damping: 22 });
  const rotateY = useSpring(ry, { stiffness: 300, damping: 22 });

  const onMouseMove = (e) => {
    const r = e.currentTarget.getBoundingClientRect();
    const px = (e.clientX - r.left) / r.width - 0.5;
    const py = (e.clientY - r.top) / r.height - 0.5;
    ry.set(px * max * 2);
    rx.set(-py * max * 2);
  };
  const onMouseLeave = () => {
    rx.set(0);
    ry.set(0);
  };

  return {
    handlers: { onMouseMove, onMouseLeave },
    style: { rotateX, rotateY, transformPerspective: 900 }
  };
}
