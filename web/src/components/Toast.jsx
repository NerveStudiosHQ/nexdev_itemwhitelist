import { useEffect } from 'react';
import { motion } from 'framer-motion';
import { FiCheckCircle, FiAlertCircle } from 'react-icons/fi';
import { spring } from '../utils/motion';

// Self-dismissing toast. Mounted/unmounted by an <AnimatePresence> in App, so
// it springs in from the right and slides out when the parent drops it.
export function Toast({ tone, message, onDone }) {
  useEffect(() => {
    const t = setTimeout(onDone, 2400);
    return () => clearTimeout(t);
  }, [onDone]);

  const success = tone === 'success';
  const Icon = success ? FiCheckCircle : FiAlertCircle;

  return (
    <motion.div
      initial={{ opacity: 0, x: 40, scale: 0.95 }}
      animate={{ opacity: 1, x: 0, scale: 1 }}
      exit={{ opacity: 0, x: 40, scale: 0.95, transition: { duration: 0.16, ease: 'easeIn' } }}
      transition={spring}
      className="fixed top-6 right-6 z-[90] flex items-center gap-3 pl-4 pr-4 py-3 rounded-ox bg-[#1a1b1e] border border-[#2c2e33] shadow-panel text-[14px] text-zinc-200 overflow-hidden"
    >
      <span
        className={`absolute left-0 top-0 bottom-0 w-[3px] ${success ? 'bg-[#4ade80]' : 'bg-[#f87171]'}`}
      />
      <Icon
        className={`w-[18px] h-[18px] shrink-0 ${success ? 'text-[#4ade80]' : 'text-[#f87171]'}`}
        strokeWidth={2.25}
      />
      <span className="leading-tight">{message}</span>
    </motion.div>
  );
}
