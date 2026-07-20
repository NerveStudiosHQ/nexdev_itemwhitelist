import { useEffect } from 'react';
import { FiAlertTriangle, FiX } from 'react-icons/fi';
import { motion } from 'framer-motion';
import { spring } from '../utils/motion';
import { t } from '../utils/i18n';

// Drop-in confirm dialog (CEF can't render the native confirm()). Mounted under
// an <AnimatePresence> so it fades + springs in and out.
export function ConfirmModal({
  title, message,
  confirmLabel, cancelLabel,
  danger, onConfirm, onCancel
}) {
  useEffect(() => {
    const onKey = (e) => {
      if (e.key === 'Escape') onCancel();
      if (e.key === 'Enter') onConfirm();
    };
    window.addEventListener('keydown', onKey, true);
    return () => window.removeEventListener('keydown', onKey, true);
  }, [onCancel, onConfirm]);

  return (
    <div className="absolute inset-0 z-[80] flex items-center justify-center">
      <motion.div
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        exit={{ opacity: 0 }}
        transition={{ duration: 0.18 }}
        className="absolute inset-0 bg-black/80"
        onMouseDown={(e) => e.target === e.currentTarget && onCancel()}
      />

      <motion.div
        initial={{ opacity: 0, scale: 0.95, y: 10 }}
        animate={{ opacity: 1, scale: 1, y: 0 }}
        exit={{ opacity: 0, scale: 0.97, y: 6, transition: { duration: 0.14, ease: 'easeIn' } }}
        transition={spring}
        className="relative w-[440px] ox-panel overflow-hidden"
        style={danger ? { borderColor: 'rgba(248,113,113,0.35)' } : undefined}
      >
        <button onClick={onCancel} className="absolute top-3 right-3 ox-btn-ghost p-1.5">
          <FiX className="w-4 h-4" />
        </button>

        <div className="px-6 pt-7 pb-5 text-center">
          <motion.div
            initial={{ scale: 0.6, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            transition={{ ...spring, delay: 0.05 }}
            className={`mx-auto w-12 h-12 rounded-full flex items-center justify-center mb-4 border ${
              danger
                ? 'bg-red-500/10 text-red-300 border-red-500/30'
                : 'bg-[#25262b] text-white border-[#373a40]'
            }`}
          >
            <FiAlertTriangle className="w-5 h-5" />
          </motion.div>

          <h3 className="text-[16px] font-bold text-white tracking-tight">{title}</h3>
          <p className="text-[13px] text-zinc-400 mt-2 leading-relaxed">{message}</p>
        </div>

        <div className="px-5 pb-5 flex gap-2.5">
          <button onClick={onCancel} className="ox-btn flex-1">{cancelLabel || t('ui.cancel')}</button>
          <button
            onClick={onConfirm}
            className={(danger ? 'ox-btn-danger' : 'ox-btn-primary') + ' flex-1'}
            autoFocus
          >
            {confirmLabel || t('ui.confirm')}
          </button>
        </div>
      </motion.div>
    </div>
  );
}
