import React from 'react';
import { createRoot } from 'react-dom/client';
import { LazyMotion, domAnimation } from 'framer-motion';
import App from './App.jsx';
import './index.css';

// `domAnimation` is the light feature set: transforms, opacity, variants and
// AnimatePresence exits — but NOT the layout-projection engine (`layout` /
// `layoutId`), which is the expensive half of framer-motion and which nothing
// here needs any more. Components use <m.*> rather than <motion.*> so only
// these features get bundled and initialised.
createRoot(document.getElementById('root')).render(
    <React.StrictMode>
        <LazyMotion features={domAnimation}>
            <App />
        </LazyMotion>
    </React.StrictMode>
);
