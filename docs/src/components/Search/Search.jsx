import { useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { learnNav, referenceNav } from '../../data/nav';
import style from './search.module.css';

function buildIndex() {
    const entries = [];
    for (const [navLabel, nav] of [['Learn', learnNav], ['Reference', referenceNav]]) {
        for (const group of nav) {
            for (const section of group.sections) {
                entries.push({
                    title: section.heading,
                    subtitle: `${navLabel} · ${group.title}`,
                    path: section.path,
                });
                for (const item of section.items) {
                    entries.push({
                        title: item.title,
                        subtitle: `${navLabel} · ${section.heading}`,
                        path: `${section.path}#${item.anchor}`,
                    });
                }
            }
        }
    }
    return entries;
}

const INDEX = buildIndex();

function score(entry, query) {
    const t = entry.title.toLowerCase();
    if (t === query) return 100;
    if (t.startsWith(query)) return 80;
    if (t.includes(query)) return 60;
    if (entry.subtitle.toLowerCase().includes(query)) return 20;
    return 0;
}

const OPEN_MS = 360;
const CLOSE_MS = 260;
const INTRO_MS = 500;
const FILTER_MS = 240;
const EASE = 'cubic-bezier(0.16, 1, 0.3, 1)';
const CLIP_FULL = 'inset(0px 0px 0px 0px round 0px)';

const reduceMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

// The element the search bar grows out of and shrinks back into: the topbar's search button, or the
// menu button where that is hidden on narrow screens
function findOrigin() {
    for (const selector of ['[data-search-trigger]', '[data-search-origin]']) {
        const el = document.querySelector(selector);
        if (el) {
            const rect = el.getBoundingClientRect();
            if (rect.width > 0 && rect.height > 0) return rect;
        }
    }
    return null;
}

// A clip-path that cuts the bar down to the origin's rectangle, or to nothing under the top edge
function clipTo(origin, bar) {
    if (!origin) return 'inset(0px 0px 100% 0px round 0px)';
    const top = Math.max(0, origin.top - bar.top);
    const bottom = Math.max(0, bar.bottom - origin.bottom);
    const left = Math.max(0, origin.left - bar.left);
    const right = Math.max(0, bar.right - origin.right);
    return `inset(${top}px ${right}px ${bottom}px ${left}px round 6px)`;
}

export default function Search() {
    const [open, setOpen] = useState(false);
    const [query, setQuery] = useState('');
    const [active, setActive] = useState(0);
    const [rendered, setRendered] = useState(false);
    const [intro, setIntro] = useState(false);
    const [highlight, setHighlight] = useState(null);
    const inputRef = useRef(null);
    const barRef = useRef(null);
    const backdropRef = useRef(null);
    const originRef = useRef(null);
    const keyboardRef = useRef(false);
    const resultRefs = useRef([]);
    const positionsRef = useRef(new Map());
    const navigate = useNavigate();

    useEffect(() => {
        function onKey(e) {
            if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
                e.preventDefault();
                setOpen((o) => !o);
            } else if (e.key === 'Escape') {
                setOpen(false);
            }
        }
        function onOpenEvent() { setOpen(true); }
        window.addEventListener('keydown', onKey);
        window.addEventListener('open-search', onOpenEvent);
        return () => {
            window.removeEventListener('keydown', onKey);
            window.removeEventListener('open-search', onOpenEvent);
        };
    }, []);

    useEffect(() => {
        if (!open) return;
        originRef.current = findOrigin();
        setRendered(true);
        setQuery('');
        setActive(0);
    }, [open]);

    // The results stagger in as they first appear, not on every keystroke
    const hasQuery = query.trim().length > 0;
    useEffect(() => {
        if (!open || !hasQuery) return;
        setIntro(true);
        const id = setTimeout(() => setIntro(false), INTRO_MS);
        return () => clearTimeout(id);
    }, [open, hasQuery]);

    useEffect(() => {
        if (open && rendered) {
            const id = setTimeout(() => inputRef.current?.focus(), 10);
            return () => clearTimeout(id);
        }
    }, [open, rendered]);

    // The bar grows out of its origin to cover the topbar
    useLayoutEffect(() => {
        if (!open || !rendered || reduceMotion()) return;
        const bar = barRef.current;
        const from = clipTo(originRef.current, bar.getBoundingClientRect());
        const animation = bar.animate(
            [{ clipPath: from }, { clipPath: CLIP_FULL }],
            { duration: OPEN_MS, easing: EASE, fill: 'backwards' }
        );
        return () => animation.cancel();
    }, [open, rendered]);

    // ...and shrinks back into it when closing, then unmounts
    useLayoutEffect(() => {
        if (open || !rendered) return;
        const bar = barRef.current;
        if (!bar || reduceMotion()) {
            setRendered(false);
            setHighlight(null);
            return;
        }
        const to = clipTo(findOrigin(), bar.getBoundingClientRect());
        const animation = bar.animate(
            [{ clipPath: CLIP_FULL }, { clipPath: to }],
            { duration: CLOSE_MS, easing: EASE, fill: 'forwards' }
        );
        animation.onfinish = () => {
            setRendered(false);
            setHighlight(null);
        };
        return () => animation.cancel();
    }, [open, rendered]);

    // The page behind the backdrop does not scroll
    useEffect(() => {
        const backdrop = backdropRef.current;
        if (!backdrop) return;
        const stop = (e) => e.preventDefault();
        backdrop.addEventListener('wheel', stop, { passive: false });
        backdrop.addEventListener('touchmove', stop, { passive: false });
        return () => {
            backdrop.removeEventListener('wheel', stop);
            backdrop.removeEventListener('touchmove', stop);
        };
    }, [rendered]);

    const results = useMemo(() => {
        const q = query.trim().toLowerCase();
        if (!q) return [];
        return INDEX
            .map((e) => ({ ...e, score: score(e, q) }))
            .filter((e) => e.score > 0)
            .sort((a, b) => b.score - a.score)
            .slice(0, 8);
    }, [query]);

    useEffect(() => setActive(0), [query]);

    // Results that stay slide up into the space left by those that go, and new ones slide in
    useLayoutEffect(() => {
        if (!rendered) {
            positionsRef.current = new Map();
            return;
        }
        const previous = positionsRef.current;
        const next = new Map();
        results.forEach((r, i) => {
            const el = resultRefs.current[i];
            if (!el) return;
            next.set(r.path, el.offsetTop);
            if (previous.size === 0 || reduceMotion()) return;
            const before = previous.get(r.path);
            if (before === undefined) {
                el.animate(
                    [{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }],
                    { duration: FILTER_MS, easing: EASE, delay: i * 10, fill: 'backwards' }
                );
            } else if (before !== el.offsetTop) {
                el.animate(
                    [{ transform: `translateY(${before - el.offsetTop}px)` }, { transform: 'none' }],
                    { duration: FILTER_MS, easing: EASE }
                );
            }
        });
        positionsRef.current = next;
    }, [results, rendered]);

    // The highlight slides to the active result
    useLayoutEffect(() => {
        const el = resultRefs.current[active];
        if (rendered && el) {
            setHighlight({ top: el.offsetTop, height: el.offsetHeight });
        } else {
            setHighlight(null);
        }
    }, [active, results, rendered]);

    // Only the keyboard scrolls the list, so a cursor resting near the bottom does not drag it along
    useEffect(() => {
        if (keyboardRef.current) {
            resultRefs.current[active]?.scrollIntoView({ block: 'nearest' });
        }
    }, [active]);

    function go(path) {
        navigate(path);
        setOpen(false);
    }

    function onKeyDown(e) {
        if (e.key === 'ArrowDown') {
            e.preventDefault();
            keyboardRef.current = true;
            setActive((a) => Math.min(a + 1, results.length - 1));
        } else if (e.key === 'ArrowUp') {
            e.preventDefault();
            keyboardRef.current = true;
            setActive((a) => Math.max(a - 1, 0));
        } else if (e.key === 'Enter') {
            e.preventDefault();
            if (results[active]) go(results[active].path);
        }
    }

    if (!rendered) return null;

    const state = open ? 'open' : 'closed';

    return (
        <>
            <div ref={backdropRef} className={style.backdrop} data-state={state} onMouseDown={() => setOpen(false)} />
            <div ref={barRef} className={style.bar} role="dialog" aria-label="Search the docs">
                <div className={style.barInner} data-state={state}>
                    <svg className={style.icon} width="18" height="18" viewBox="0 0 18 18" fill="none">
                        <circle cx="7.5" cy="7.5" r="5.25" stroke="currentColor" strokeWidth="1.6" />
                        <path d="M11.5 11.5L16 16" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
                    </svg>
                    <input
                        ref={inputRef}
                        className={style.input}
                        placeholder="Search the docs..."
                        aria-label="Search the docs"
                        value={query}
                        onChange={(e) => setQuery(e.target.value)}
                        onKeyDown={onKeyDown}
                    />
                    <button className={style.close} onClick={() => setOpen(false)} aria-label="Close search">
                        <span className={style.esc}>esc</span>
                        <svg className={style.x} width="14" height="14" viewBox="0 0 14 14" fill="none">
                            <path d="M2 2l10 10M12 2L2 12" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
                        </svg>
                    </button>
                </div>
            </div>
            {hasQuery && (
            <div className={style.panel} data-state={state}>
                <div className={`${style.results} ${intro ? style.intro : ''}`} onMouseDown={(e) => e.stopPropagation()}>
                    {highlight && results.length > 0 && (
                        <div
                            className={style.highlight}
                            style={{ transform: `translateY(${highlight.top}px)`, height: highlight.height }}
                        />
                    )}
                    {results.length === 0 && (
                        <p className={style.empty}>No results for &ldquo;{query}&rdquo;</p>
                    )}
                    {results.map((r, i) => (
                        <div
                            key={r.path}
                            ref={(el) => (resultRefs.current[i] = el)}
                            className={`${style.result} ${i === active ? style.active : ''}`}
                            style={{ '--i': i }}
                            onMouseEnter={() => {
                                keyboardRef.current = false;
                                setActive(i);
                            }}
                            onClick={() => go(r.path)}
                        >
                            <p className={style.resultTitle}>{r.title}</p>
                            <p className={style.resultSubtitle}>{r.subtitle}</p>
                        </div>
                    ))}
                </div>
            </div>
            )}
        </>
    );
}
