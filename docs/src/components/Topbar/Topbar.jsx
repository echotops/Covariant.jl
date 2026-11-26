import { useEffect, useRef, useState } from 'react';
import { Link, useLocation } from 'react-router-dom';
import style from './topbar.module.css';
import github from '../../assets/github.svg'

const NAV_ITEMS = [
    { label: 'Learn', to: '/learn/getting-started' },
    { label: 'Reference', to: '/reference/geometric-objects' },
    { label: 'Gallery', to: '/gallery' },
];

export default function Topbar() {
    const [open, setOpen] = useState(false);
    const { pathname } = useLocation();
    const menuRef = useRef(null);

    useEffect(() => setOpen(false), [pathname]);

    useEffect(() => {
        if (!open) return;
        const onClick = (e) => {
            if (menuRef.current && !menuRef.current.contains(e.target)) setOpen(false);
        };
        document.addEventListener('mousedown', onClick);
        return () => document.removeEventListener('mousedown', onClick);
    }, [open]);

    return (
        <header className={style.topbar} ref={menuRef}>
            <Link className={style.logo} to="/home">
                <p>Covariant.jl</p>
            </Link>
            <nav className={style.navbar}>
                {NAV_ITEMS.map((item) => (
                    <Link key={item.label} className={style.navitem} to={item.to}>
                        <p>{item.label}</p>
                    </Link>
                ))}
            </nav>
            <button
                className={style.search}
                data-search-trigger
                onClick={() => window.dispatchEvent(new CustomEvent('open-search'))}
                aria-label="Search"
            >
                <svg className={style.searchIcon} width="15" height="15" viewBox="0 0 18 18" fill="none">
                    <circle cx="7.5" cy="7.5" r="5.25" stroke="currentColor" strokeWidth="1.6" />
                    <path d="M11.5 11.5L16 16" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
                </svg>
                <p>Search the docs...</p>
                <span className={style.searchKbd}>⌘K</span>
            </button>
            <div className={style.vbar}></div>
            <a className={style.external} href='https://github.com/echotops/Covariant.jl' target='_blank'>
                <img src={github} height="25px"></img>
            </a>
            <button
                className={`${style.menuToggle} ${open ? style.open : ''}`}
                data-search-origin
                onClick={() => setOpen((o) => !o)}
                aria-label="Toggle menu"
                aria-expanded={open}
            >
                <span></span>
                <span></span>
                <span></span>
            </button>
            <nav className={`${style.mobileMenu} ${open ? style.show : ''}`}>
                <button
                    className={style.mobileNavitem}
                    onClick={() => {
                        setOpen(false);
                        window.dispatchEvent(new CustomEvent('open-search'));
                    }}
                >
                    Search
                </button>
                {NAV_ITEMS.map((item) => (
                    <Link key={item.label} className={style.mobileNavitem} to={item.to}>
                        {item.label}
                    </Link>
                ))}
                <a className={style.mobileNavitem} href='https://github.com/echotops/Covariant.jl' target='_blank'>
                    View on GitHub
                </a>
            </nav>
        </header>
    );
}
