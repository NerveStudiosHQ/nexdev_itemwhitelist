// Minimal accent-themed loading ring shown while the list is fetched.
// Pure CSS `animate-spin` — an infinite framer-motion rotate ran a JS frame
// loop for the entire time the panel was loading; the compositor does this one
// for free on its own thread.
export function Spinner() {
  return (
    <div className="min-h-full flex items-center justify-center py-16">
      <span className="w-7 h-7 rounded-full border-2 border-[#373a40] border-t-white animate-spin" />
    </div>
  );
}
