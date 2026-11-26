import { useEffect, useRef } from 'react';
import Prism from 'prismjs';
import 'prismjs/components/prism-julia';
import style from './code.module.css';

export default function CodeBlock({ code, inset = 0, result = null, img = null, video = null, wide = false, lang = 'julia' }) {
    const ref = useRef(null);

    useEffect(() => {
        if (ref.current) Prism.highlightElement(ref.current);
    }, [code]);

    const copy = () => {
        navigator.clipboard.writeText(code).then(() => {
            const btn = ref.current.closest('[data-block="code-block"]').querySelector('[data-block="code-copy"]');
            const orig = btn.textContent;
            btn.textContent = 'copied';
            btn.style.color = 'var(--accent)';
            setTimeout(() => { btn.textContent = orig; btn.style.color = ''; }, 1500);
        });
    };

    return (
        <div className={style.codeblock} style={{ marginLeft: `calc(var(--page-pad) + ${inset / 60} * var(--code-inset))` }} data-block="code-block">
            <span className={style.codecopy} onClick={copy} data-block="code-copy">copy</span>
            <pre><code ref={ref} className={`language-${lang}`}>{code}</code></pre>
            <div className={`${style.result} ${result === null ? style.hide : ''}`}>{result}</div>
            {img !== null && (
                <div className={style.imgblock}>
                    <img className={`${style.img} ${wide ? style.wide : ''}`} src={img} alt="Output of the example above" loading="lazy" decoding="async" />
                </div>
            )}
            {video !== null && (
                <div className={style.imgblock}>
                    <video className={style.img} src={video} autoPlay loop muted playsInline aria-label="Animated output of the example above" />
                </div>
            )}
        </div>
    );
}