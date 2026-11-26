import CodeSimple from '../Code/CodeSimple';
import CodeInline from '../Code/CodeInline';
import style from './docs.module.css'

export default function TypeDocs({ id, name, code, description, fields=[], children }) {
    return (
        <div className={style.docs} id={id}>
            <h2 className="learn-title">{name}</h2>
            <CodeSimple lang="julia" code={code} />
            <div className="learn-body">{description}</div>
            {fields.length != 0 && <h3 className="learn-heading">Fields</h3>}
            {fields.map((item) => (
                <div key={item[0]} className={style.attribute}>
                    <p className={style.title}>{item[0]}<CodeInline code={item[1]}></CodeInline></p>
                    <p className="learn-body">{item[2]}</p>
                </div>
            ))}
            {children}
        </div>
    );
}
