import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
    FiAlertCircle,
    FiBriefcase,
    FiCheckCircle,
    FiCrosshair,
    FiGlobe,
    FiInbox,
    FiLoader,
    FiPackage,
    FiPlus,
    FiSearch,
    FiShield,
    FiTrash2,
    FiUser,
    FiX
} from 'react-icons/fi';
import { nui } from './nui.js';
import nexLogo from './assets/nex-logo.png';

const SCOPES = [
    { value: 'global', label: 'Global', icon: FiGlobe, hint: 'Soulbound — nobody can transfer.' },
    { value: 'job', label: 'Job', icon: FiBriefcase, hint: 'Only members of this job can have / trade it.' },
    { value: 'identifier', label: 'Player', icon: FiUser, hint: 'Only this player (by server ID or identifier) can have it.' }
];

function Toast({ tone, message, onDone }) {
    const [exiting, setExiting] = useState(false);

    useEffect(() => {
        const t = setTimeout(() => setExiting(true), 2200);
        return () => clearTimeout(t);
    }, [message]);

    useEffect(() => {
        if (!exiting) return;
        const t = setTimeout(onDone, 200);
        return () => clearTimeout(t);
    }, [exiting, onDone]);

    const Icon = tone === 'success' ? FiCheckCircle : FiAlertCircle;

    return (
        <div
            className={
                'fixed top-6 right-6 z-50 flex items-center gap-3 px-4 py-3 bg-ox-card border border-ox-border-light rounded-ox shadow-2xl text-[13px] text-ox-text ' +
                (exiting ? 'fade-out' : 'fade-in')
            }
        >
            <Icon className="w-4 h-4 text-ox-bright" strokeWidth={2.25} />
            <span>{message}</span>
        </div>
    );
}

function Tab({ active, label, count, icon: Icon, onClick }) {
    return (
        <button
            type="button"
            onClick={onClick}
            className={
                'flex-1 flex items-center justify-center gap-2 px-4 py-2 rounded-ox-sm text-[13px] font-medium transition-all duration-150 ' +
                (active
                    ? 'bg-ox-bright text-ox-bg shadow-sm'
                    : 'text-ox-subtle hover:text-ox-bright hover:bg-white/5')
            }
        >
            <Icon className="w-4 h-4" strokeWidth={2.25} />
            <span>{label}</span>
            <span
                className={
                    'ml-1 font-mono text-[10px] px-1.5 py-0.5 rounded-ox-sm tabular-nums ' +
                    (active ? 'bg-ox-bg/15 text-ox-bg' : 'bg-white/10 text-ox-subtle')
                }
            >
                {count}
            </span>
        </button>
    );
}

function ScopeBadge({ entry }) {
    const scope = entry.scope || 'global';
    const map = {
        global: { Icon: FiGlobe, label: 'Global', tone: 'bg-ox-bright text-ox-bg' },
        job: { Icon: FiBriefcase, label: entry.scopeValue || 'job', tone: 'bg-white/10 text-ox-bright' },
        identifier: { Icon: FiUser, label: entry.scopeValue || 'player', tone: 'bg-white/10 text-ox-bright' }
    };
    const { Icon, label, tone } = map[scope];
    return (
        <span
            className={
                'inline-flex items-center gap-1 px-2 py-0.5 rounded-ox-sm text-[11px] font-medium ' + tone
            }
            title={scope === 'identifier' ? entry.scopeValue : undefined}
        >
            <Icon className="w-3 h-3" strokeWidth={2.5} />
            <span className={scope === 'identifier' ? 'font-mono max-w-[120px] truncate' : ''}>
                {label}
            </span>
        </span>
    );
}

function ItemImage({ name }) {
    const [failed, setFailed] = useState(false);
    const src = `nui://ox_inventory/web/images/${(name || '').toLowerCase()}.png`;
    return (
        <div className="w-9 h-9 rounded-ox-sm bg-ox-elevated border border-ox-border flex items-center justify-center text-ox-subtle shrink-0 overflow-hidden">
            {failed ? (
                <FiShield className="w-4 h-4" strokeWidth={2.25} />
            ) : (
                <img
                    src={src}
                    alt={name}
                    onError={() => setFailed(true)}
                    draggable={false}
                    className="w-7 h-7 object-contain select-none pointer-events-none"
                />
            )}
        </div>
    );
}

function Row({ entry, onRemove, busy }) {
    return (
        <div className="group flex items-center justify-between gap-3 px-3 py-2.5 rounded-ox-sm hover:bg-ox-hover/60 transition-colors duration-150">
            <div className="flex items-center gap-3 min-w-0 flex-1">
                <ItemImage name={entry.name} />
                <div className="min-w-0">
                    <div className="text-[14px] font-semibold text-ox-bright truncate font-mono tracking-tight">
                        {entry.name}
                    </div>
                    {entry.addedBy ? (
                        <div className="text-[12px] text-ox-subtle truncate">added by {entry.addedBy}</div>
                    ) : null}
                </div>
            </div>
            <ScopeBadge entry={entry} />
            <button
                type="button"
                disabled={busy}
                onClick={() => onRemove(entry)}
                className="opacity-0 group-hover:opacity-100 disabled:opacity-30 p-2 rounded-ox-sm text-ox-muted hover:text-ox-bright hover:bg-white/10 transition-all duration-150"
                title="Remove"
            >
                <FiTrash2 className="w-4 h-4" strokeWidth={2.25} />
            </button>
        </div>
    );
}

function Empty({ label }) {
    return (
        <div className="flex flex-col items-center justify-center py-14 text-ox-subtle">
            <FiInbox className="w-8 h-8 mb-3" strokeWidth={1.75} />
            <div className="text-[14px] font-medium text-ox-text">No {label} whitelisted yet</div>
            <div className="text-[12px] text-ox-subtle mt-1">Use the field below to add one</div>
        </div>
    );
}

function Spinner() {
    return (
        <div className="flex items-center justify-center py-14 text-ox-subtle">
            <FiLoader className="w-6 h-6 animate-spin" strokeWidth={2.25} />
        </div>
    );
}

function ScopeSelector({ value, onChange }) {
    return (
        <div className="flex gap-1 p-1 bg-ox-bg/60 border border-ox-border rounded-ox">
            {SCOPES.map(({ value: v, label, icon: Icon }) => {
                const active = value === v;
                return (
                    <button
                        key={v}
                        type="button"
                        onClick={() => onChange(v)}
                        className={
                            'flex-1 flex items-center justify-center gap-1.5 px-3 py-1.5 rounded-ox-sm text-[12px] font-medium transition-all duration-150 ' +
                            (active
                                ? 'bg-ox-bright text-ox-bg shadow-sm'
                                : 'text-ox-subtle hover:text-ox-bright hover:bg-white/5')
                        }
                    >
                        <Icon className="w-3.5 h-3.5" strokeWidth={2.25} />
                        {label}
                    </button>
                );
            })}
        </div>
    );
}

export default function App() {
    const [visible, setVisible] = useState(false);
    const [closing, setClosing] = useState(false);
    const [tab, setTab] = useState('item');
    const [list, setList] = useState({ items: [], weapons: [] });
    const [loading, setLoading] = useState(true);
    const [busy, setBusy] = useState(false);
    const [search, setSearch] = useState('');
    const [draft, setDraft] = useState('');
    const [scope, setScope] = useState('global');
    const [scopeValue, setScopeValue] = useState('');
    const [toast, setToast] = useState(null);
    const inputRef = useRef(null);

    const doClose = useCallback(() => {
        if (closing) return;
        setClosing(true);
        setTimeout(() => {
            nui('close');
        }, 200);
    }, [closing]);

    const refresh = useCallback(async () => {
        const res = await nui('getList');
        setList({
            items: (res && res.items) || [],
            weapons: (res && res.weapons) || []
        });
    }, []);

    useEffect(() => {
        const onMsg = async (evt) => {
            const data = evt.data || {};
            if (data.action === 'open') {
                setClosing(false);
                setVisible(true);
                document.getElementById('root')?.classList.add('open');
                setLoading(true);
                await refresh();
                setLoading(false);
            } else if (data.action === 'close') {
                setVisible(false);
                setClosing(false);
                document.getElementById('root')?.classList.remove('open');
                setSearch('');
                setDraft('');
                setScope('global');
                setScopeValue('');
            }
        };
        window.addEventListener('message', onMsg);
        return () => window.removeEventListener('message', onMsg);
    }, [refresh]);

    useEffect(() => {
        const onKey = (e) => {
            if (e.key === 'Escape') doClose();
        };
        window.addEventListener('keydown', onKey);
        return () => window.removeEventListener('keydown', onKey);
    }, [doClose]);

    const showToast = (tone, message) => setToast({ tone, message, id: Date.now() });

    const handleAdd = async () => {
        const name = draft.trim();
        if (!name || busy) return;
        if (scope !== 'global' && !scopeValue.trim()) {
            showToast('error', scope === 'job' ? 'Enter a job name' : 'Enter a server ID or identifier');
            return;
        }
        setBusy(true);
        const res = await nui('addEntry', {
            type: tab,
            name,
            scope,
            scopeValue: scope === 'global' ? null : scopeValue.trim()
        });
        setBusy(false);
        if (res?.ok) {
            setDraft('');
            setScopeValue('');
            inputRef.current?.focus();
            await refresh();
            showToast('success', res.message || 'Added');
        } else {
            showToast('error', res?.message || 'Failed to add');
        }
    };

    const handleRemove = async (entry) => {
        if (busy) return;
        setBusy(true);
        const res = await nui('removeEntry', { id: entry.id });
        setBusy(false);
        if (res?.ok) {
            await refresh();
            showToast('success', res.message || 'Removed');
        } else {
            showToast('error', res?.message || 'Failed to remove');
        }
    };

    const entries = tab === 'item' ? list.items : list.weapons;
    const filtered = useMemo(() => {
        if (!search) return entries;
        const q = search.toLowerCase();
        return entries.filter(
            (e) =>
                e.name.toLowerCase().includes(q) ||
                (e.scopeValue && e.scopeValue.toLowerCase().includes(q))
        );
    }, [entries, search]);

    const scopeHint = SCOPES.find((s) => s.value === scope)?.hint;

    if (!visible) return null;

    return (
        <div
            className={
                'fixed inset-0 flex items-center justify-center bg-black/70 backdrop-blur-sm ' +
                (closing ? 'fade-out' : 'fade-in')
            }
        >
            <div
                className={
                    'w-[720px] max-w-[94vw] max-h-[90vh] flex flex-col bg-ox-surface border border-ox-border rounded-ox-lg shadow-2xl overflow-hidden ' +
                    (closing ? 'scale-out' : 'scale-in')
                }
            >
                {/* Header */}
                <div className="flex items-center justify-between px-6 py-5 border-b border-ox-border">
                    <div className="flex items-center gap-3">
                        <div className="w-9 h-9 rounded-ox bg-ox-bright text-ox-bg flex items-center justify-center">
                            <FiShield className="w-5 h-5" strokeWidth={2.25} />
                        </div>
                        <div>
                            <div className="text-[15px] font-semibold tracking-tight text-ox-bright leading-tight">
                                Item Whitelist
                            </div>
                            <div className="text-[12px] text-ox-subtle mt-0.5">NEX · ox_inventory</div>
                        </div>
                    </div>
                    <button
                        type="button"
                        onClick={doClose}
                        className="p-2 rounded-full text-ox-subtle hover:text-ox-bright hover:bg-white/10 transition-colors duration-150"
                        title="Close (Esc)"
                    >
                        <FiX className="w-5 h-5" strokeWidth={2.25} />
                    </button>
                </div>

                {/* Tabs */}
                <div className="px-6 pt-5 pb-3">
                    <div className="flex gap-1 p-1 bg-ox-bg/60 border border-ox-border rounded-ox">
                        <Tab
                            active={tab === 'item'}
                            label="Items"
                            icon={FiPackage}
                            count={list.items.length}
                            onClick={() => setTab('item')}
                        />
                        <Tab
                            active={tab === 'weapon'}
                            label="Weapons"
                            icon={FiCrosshair}
                            count={list.weapons.length}
                            onClick={() => setTab('weapon')}
                        />
                    </div>
                </div>

                {/* Search */}
                <div className="px-6 pb-3">
                    <div className="relative">
                        <FiSearch
                            className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-ox-subtle pointer-events-none"
                            strokeWidth={2.25}
                        />
                        <input
                            type="text"
                            value={search}
                            onChange={(e) => setSearch(e.target.value)}
                            placeholder={`Search ${tab === 'item' ? 'items' : 'weapons'}...`}
                            className="w-full bg-ox-card border border-ox-border focus:border-ox-border-light rounded-ox pl-10 pr-3 py-2.5 text-[14px] font-medium placeholder:text-ox-subtle placeholder:font-normal text-ox-bright transition-colors duration-150"
                        />
                    </div>
                </div>

                {/* List */}
                <div className="flex-1 px-3 pb-2 overflow-y-auto scroll-area min-h-[200px]">
                    <div key={tab} className="fade-in">
                        {loading ? (
                            <Spinner />
                        ) : filtered.length === 0 ? (
                            <Empty label={tab === 'item' ? 'items' : 'weapons'} />
                        ) : (
                            <div className="px-1 space-y-0.5">
                                {filtered.map((entry, i) => (
                                    <div
                                        key={entry.id}
                                        className="slide-up"
                                        style={{ animationDelay: `${Math.min(i, 12) * 25}ms` }}
                                    >
                                        <Row
                                            entry={entry}
                                            onRemove={handleRemove}
                                            busy={busy}
                                        />
                                    </div>
                                ))}
                            </div>
                        )}
                    </div>
                </div>

                {/* Add row */}
                <div className="px-6 py-4 border-t border-ox-border bg-ox-bg/40 space-y-2">
                    <ScopeSelector value={scope} onChange={setScope} />

                    {scope !== 'global' ? (
                        <div className="slide-down-in overflow-hidden">
                            <input
                                type="text"
                                value={scopeValue}
                                onChange={(e) => setScopeValue(e.target.value)}
                                onKeyDown={(e) => {
                                    if (e.key === 'Enter') handleAdd();
                                }}
                                placeholder={
                                    scope === 'job'
                                        ? 'Job name (e.g. police)'
                                        : 'Player server ID (e.g. 12) or identifier'
                                }
                                className="w-full bg-ox-card border border-ox-border focus:border-ox-border-light rounded-ox px-3 py-2.5 text-[14px] font-medium placeholder:text-ox-subtle placeholder:font-normal text-ox-bright font-mono transition-colors duration-150"
                            />
                        </div>
                    ) : null}

                    <div className="flex gap-2">
                        <input
                            ref={inputRef}
                            type="text"
                            value={draft}
                            onChange={(e) => setDraft(e.target.value)}
                            onKeyDown={(e) => {
                                if (e.key === 'Enter') handleAdd();
                            }}
                            placeholder={
                                tab === 'item'
                                    ? 'item_name (e.g. radio)'
                                    : 'WEAPON_NAME (e.g. WEAPON_PISTOL)'
                            }
                            className="flex-1 bg-ox-card border border-ox-border focus:border-ox-border-light rounded-ox px-3 py-2.5 text-[14px] font-medium placeholder:text-ox-subtle placeholder:font-normal text-ox-bright font-mono transition-colors duration-150"
                        />
                        <button
                            type="button"
                            disabled={busy || !draft.trim() || (scope !== 'global' && !scopeValue.trim())}
                            onClick={handleAdd}
                            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-ox bg-ox-bright text-ox-bg text-[13px] font-semibold hover:bg-ox-text active:scale-[0.98] disabled:bg-white/15 disabled:text-ox-muted disabled:cursor-not-allowed transition-all duration-150"
                        >
                            <FiPlus className="w-4 h-4" strokeWidth={2.75} />
                            Add
                        </button>
                    </div>

                    <div key={scope} className="fade-in text-[12px] text-ox-subtle">{scopeHint}</div>
                </div>

                {/* NEX Development credits */}
                <div className="px-6 py-3 flex items-center justify-center gap-2.5 bg-ox-bg border-t border-ox-border">
                    <span className="text-[12px] text-ox-subtle font-medium">Created by</span>
                    <img
                        src={nexLogo}
                        alt="NEX.dev"
                        className="h-5 w-auto select-none pointer-events-none"
                        draggable={false}
                    />
                </div>
            </div>

            {toast ? (
                <Toast key={toast.id} tone={toast.tone} message={toast.message} onDone={() => setToast(null)} />
            ) : null}
        </div>
    );
}
