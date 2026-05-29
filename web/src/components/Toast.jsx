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
      className="fixed top-6 right-6 z-[90] flex items-center gap-3 pl-3.5 pr-4 py-3 rounded-nex bg-gradient-panel shadow-modal text-[13px] text-nex-text overflow-hidden"
      style={{
        boxShadow: success
          ? '0 20px 40px -12px rgba(0,0,0,0.8), 0 0 0 1px rgba(74,222,128,0.30), 0 0 28px -8px rgba(74,222,128,0.35), inset 0 1px 0 rgba(255,255,255,0.05)'
          : '0 20px 40px -12px rgba(0,0,0,0.8), 0 0 0 1px rgba(248,113,113,0.30), 0 0 28px -8px rgba(248,113,113,0.35), inset 0 1px 0 rgba(255,255,255,0.05)'
      }}
    >
      <span
        className={`absolute left-0 top-0 bottom-0 w-[3px] ${success ? 'bg-nex-success' : 'bg-nex-danger'}`}
      />
      <Icon
        className={`w-[18px] h-[18px] shrink-0 ${success ? 'text-nex-success' : 'text-nex-danger'}`}
        strokeWidth={2.25}
      />
      <span className="leading-tight">{message}</span>
    </motion.div>
  );
}
