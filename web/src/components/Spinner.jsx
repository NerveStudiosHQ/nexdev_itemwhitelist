import { motion } from 'framer-motion';

// Minimal accent-themed loading ring shown while the list is fetched.
export function Spinner() {
  return (
    <div className="flex items-center justify-center py-16">
      <motion.span
        className="w-7 h-7 rounded-full border-2 border-[#373a40] border-t-white"
        animate={{ rotate: 360 }}
        transition={{ duration: 0.8, repeat: Infinity, ease: 'linear' }}
      />
    </div>
  );
}
