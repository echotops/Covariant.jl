"""Regenerates the runnable examples in examples/ from the code blocks on the docs pages.

    python3 docs/scripts/make_examples.py

Every Learn page and every Reference entry becomes one Julia function, in examples/learn/<Page>.jl and
examples/reference/<Page>.jl, with the docs' printed output kept as a comment under each block. The docs pages
are the source of truth, so edit the examples there and run this again.
"""
import glob
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', 'src', 'pages')
OUT = os.path.join(HERE, '..', '..', 'examples')
PLOT_PAGES = {'Visualization', 'Solver', 'SurfacesPaths', 'ScalarFields', 'VectorFields', 'Geodesics', 'ParallelTransport', 'CoordinateChanges', 'AdvancedPlots', 'CovectorFields'}
Q = '"' * 3


def snake(name):
    return re.sub(r'(?<!^)(?=[A-Z])', '_', name).lower().replace('&', 'and')


def blocks_of(path):
    """The code blocks of a docs page: those outside any entry, and those inside each FunctionDocs."""
    s = open(path).read()
    page, groups, cur = [], [], None
    for m in re.finditer(r"<FunctionDocs\b(.*?)>|</FunctionDocs>|<CodeBlock\b(.*?)/>", s, re.S):
        t = m.group(0)
        if t.startswith('<FunctionDocs'):
            idm = re.search(r'\bid="([^"]+)"', t)
            cur = (idm.group(1) if idm else 'entry', [])
        elif t.startswith('</FunctionDocs'):
            if cur:
                groups.append(cur)
                cur = None
        else:
            body = m.group(2)
            if 'lang="julia pkg"' in body:
                continue
            c = re.search(r"code=\{\s*`(.*?)`\s*\}", body, re.S)
            if not c:
                continue
            code = c.group(1)
            r = re.search(r"result=\{\s*`(.*?)`\s*\}", body, re.S)
            res = r.group(1) if r else None
            lines = code.split('\n')
            if any(l.startswith('julia>') for l in lines) or 'record(' in code:
                continue
            lines = [l for l in lines if not re.match(r'\s*using \w+\s*$', l)]
            code = '\n'.join(lines).strip('\n')
            if code.strip():
                (cur[1] if cur else page).append((code, res))
    return page, groups


def block_text(code, res):
    if res and res.lstrip().startswith('ERROR'):
        head = '    @throws begin'
    elif res and len(re.findall(r'^(?:\(\d+, \d+\)-(?:Tensor|Basis)|T[\^_])', res, re.M)) >= 2:
        head = '    @ex results begin'
    elif res:
        head = '    @ex result begin'
    else:
        head = '    @ex begin'
    out = [head]
    for l in code.split('\n'):
        out.append('        ' + l if l.strip() else '')
    if res:
        out.append('        # Docs output:')
        for l in res.split('\n'):
            out.append('        #   ' + l)
    out.append('    end')
    return '\n'.join(out)


def collect():
    """(kind, function name, description, blocks, needs the plotting setup) for every example function."""
    funcs = []
    for kind in ['learn', 'reference']:
        for path in sorted(glob.glob(f'{ROOT}/{kind}/*.jsx')):
            page = os.path.basename(path)[:-4]
            pg, groups = blocks_of(path)
            plot = page in PLOT_PAGES
            sn = snake(page)
            if kind == 'learn':
                if pg:
                    funcs.append(('learn', f'learn_{sn}', f'learn/{page}', pg, plot))
            else:
                for gid, bl in groups:
                    funcs.append(('ref', f"ref_{sn}_{gid.replace('-', '_')}", f'reference/{page} #{gid}', bl, plot))
                if pg:
                    funcs.append(('ref', f'ref_{sn}', f'reference/{page}', pg, plot))
    return funcs


HELPERS = f'''using Covariant
using Symbolics
using DifferentialEquations
using GLMakie

{Q}
Internal. Statements in an example that are not displayed: assignments, definitions, and plot calls
{Q}
const _quiet = (:(=), :function, :for, :while, :if, :let, :using, :import, :local, :global, :const, :macro, :(+=), :(-=))
_shows(s) = !(s isa Expr && (s.head in _quiet || (s.head == :macrocall && string(s.args[1]) == "@variables") ||
                             (s.head == :call && s.args[1] in (:plot_surface!, :plot_scalar!, :plot_vectors!, :plot_path!))))
_show(x) = (x === nothing || x isa Makie.AbstractPlot || x isa Makie.Figure) ? nothing : (display(x); nothing)

{Q}
Internal. Whether a statement is an assignment, rather than a function definition
{Q}
_assigns(s) = s isa Expr && s.head == :(=) && !(s.args[1] isa Expr && s.args[1].head == :call)

{Q}
Internal. Runs a block of statements in the calling function's scope, displaying the value of each one
like a REPL would. With `result`, the docs show the block's output, so its last assignment is displayed too,
and with `results`, where the docs show several outputs, every assignment is
{Q}
macro ex(mode, block)
    return _ex(block, mode in (:result, :results), mode === :results)
end

macro ex(block)
    return _ex(block, false, false)
end

function _ex(block, result, every)
    stmts = filter(s -> !(s isa LineNumberNode), block.args)
    every = every && all(_assigns, stmts)
    out = Expr(:block)
    for s in block.args
        if s isa LineNumberNode
            push!(out.args, s)
        elseif _shows(s) || (result && _assigns(s) && (every || s === last(stmts)))
            push!(out.args, :(_show($(esc(s)))))
        else
            push!(out.args, esc(s))
        end
    end
    return out
end

{Q}
Internal. Runs a block of statements that is expected to throw, printing the error
{Q}
macro throws(block)
    return quote
        try
            $(esc(block))
            println("Expected an error, but there was none")
        catch err
            println("ERROR: ", sprint(showerror, err))
        end
    end
end

{Q}
Internal. The unit sphere, its embedding, and an axis, which the plotting examples continue from
{Q}
function _plot_context()
    @variables θ φ
    embedding(u, v) = [cos(v)*sin(u), sin(v)*sin(u), cos(u)]
    θs = range(0.1, π-0.1, 30)
    φs = range(0, 2π, 30)
    M = Manifold((θ, φ), embedding; ranges=(θs, φs))
    fig = Figure()
    ax3 = Axis3(fig[1, 1])
    return (; θ, φ, embedding, θs, φs, M, fig, ax3)
end

const _helpers_loaded = true
'''

PAGE_HEAD = 'isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))\n'

LIST = '''{Q}
Internal. The list of KIND example functions
{Q}
const EXAMPLES_KINDU = [
NAMES]

{Q}
Every KIND example function, one per docs page or entry

Run one by name, such as `@@EX@@()`. Plotting examples return the Figure.
{Q}
examples_KIND() = foreach(f -> println(nameof(f)), EXAMPLES_KINDU)

{Q}
Run every KIND example, reporting any that error, and return the names of the failures
{Q}
function run_KIND()
    failed = Symbol[]
    for f in EXAMPLES_KINDU
        try
            redirect_stdout(devnull) do
                f()
            end
        catch err
            push!(failed, nameof(f))
            println("FAILED ", nameof(f), ": ", sprint(showerror, err)[1:min(end, 200)])
        end
    end
    println(length(EXAMPLES_KINDU) - length(failed), " of ", length(EXAMPLES_KINDU), " examples ran")
    return failed
end
'''


def write_tree():
    import shutil
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(f'{OUT}/learn')
    os.makedirs(f'{OUT}/reference')
    open(f'{OUT}/helpers.jl', 'w').write(HELPERS)
    pages, order = {}, {'learn': [], 'ref': []}
    for kind, name, desc, blocks, plot in collect():
        pages.setdefault((kind, desc.split(' ')[0].split('/')[1]), []).append((name, desc, blocks, plot))
        order[kind].append(name)
    loader = ['include(joinpath(@__DIR__, "helpers.jl"))\n']
    for kind in ['learn', 'ref']:
        folder = 'learn' if kind == 'learn' else 'reference'
        for (k, page), funcs in pages.items():
            if k != kind:
                continue
            out = [PAGE_HEAD]
            for name, desc, blocks, plot in funcs:
                out.append(f'{Q}\nExamples from the docs page {desc}\n{Q}')
                out.append(f'function {name}()')
                if plot:
                    out.append('    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()')
                out.extend(block_text(code, res) for code, res in blocks)
                if plot or any('Figure()' in c or 'ax3' in c for c, _ in blocks):
                    out.append('    return fig')
                out.append('end\n')
            open(f'{OUT}/{folder}/{page}.jl', 'w').write('\n'.join(out))
            loader.append(f'include(joinpath(@__DIR__, "{folder}", "{page}.jl"))')
        loader.append('')
    for kind, example in [('learn', 'learn_tensor_algebra'), ('ref', 'ref_curvature_riemann')]:
        names = ''.join(f'    {n},\n' for n in order[kind])
        loader.append(LIST.replace('{Q}', Q).replace('KINDU', kind.upper()).replace('KIND', kind)
                      .replace('NAMES', names).replace('@@EX@@', example))
    open(f'{OUT}/examples.jl', 'w').write('\n'.join(loader))
    print(f"{len(pages)} pages, {sum(len(v) for v in order.values())} functions written to {os.path.relpath(OUT)}")


if __name__ == '__main__':
    write_tree()
