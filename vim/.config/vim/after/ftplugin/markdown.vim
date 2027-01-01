" ===============================================================
" OPTIONS
" ===============================================================

let g:markdown_fenced_languages = ['python', 'javascript', 'typescript', 'html', 'css', 'bash', 'vim', 'go', 'mermaid']
let g:markdown_frontmatter = 1
let g:markdown_json_frontmatter = 1
let g:markdown_recommended_style=0
let g:markdown_toml_frontmatter = 1

setlocal formatoptions=croqnv1j

setlocal conceallevel=2
setlocal concealcursor=nvic

setlocal wrap " wrap lines
setlocal tabstop=2 " number of visual spaces per tab
setlocal softtabstop=2 " number of spaces in tab when editing
setlocal shiftwidth=2 " number of spaces when indenting with <> keys
setlocal expandtab " use spaces for tabs

" ===============================================================
" MAPPINGS
" ===============================================================

" bold
vnoremap <buffer> <leader>b c*<C-r>"*<Esc>
" italic
vnoremap <buffer> <leader>i c_<C-r>"_<Esc>
" strikethrough
vnoremap <buffer> <leader>s c~<C-r>"~<Esc>
" monospace
vnoremap <buffer> <leader>d c`<C-r>"`<Esc>
" link
vnoremap <buffer> <leader>l c[<C-r>"]()<Esc>i
" codeblock
inoremap <buffer> ``` ```<CR><CR>```<Up>

" toggle checkboxes
nnoremap <buffer> <silent> <leader>x :let w=winsaveview()<Bar>keeppatterns s/\v^(\s*[-*+]\s+\[)\zs[ xX]\ze(\])/\=submatch(0) ==# ' ' ? 'x' : ' '/e<Bar>call winrestview(w)<CR>
vnoremap <buffer> <silent> <leader>x :keeppatterns s/\v^(\s*[-*+]\s+\[)\zs[ xX]\ze(\])/\=submatch(0) ==# ' ' ? 'x' : ' '/e<CR>

" navigate over visual lines
nnoremap <buffer> j gj
nnoremap <buffer> k gk
nnoremap <buffer> 0 g0
nnoremap <buffer> $ g$
vnoremap <buffer> j gj
vnoremap <buffer> k gk
vnoremap <buffer> 0 g0
vnoremap <buffer> $ g$

" idempotently set the heading level for a line
function! s:SetHeading(level) abort
  " original cursor position
  let l:line = getline('.')
  let l:col = col('.')

  if a:level == 0
    let l:new_line = substitute(l:line, '\v^(\s*)#+\s+', '\1', '')
  else
    let l:target = repeat('#', a:level) . ' '
    if l:line =~# '\v^\s*#+\s+' " if line starts with #
      let l:new_line = substitute(l:line, '\v^(\s*)#+\s+', '\1' . l:target, '')
    else
      let l:new_line = substitute(l:line, '\v^(\s*)', '\1' . l:target, '')
    endif
  endif
  call setline('.', l:new_line)

  " restore cursor with length difference
  let l:diff = strlen(l:new_line) - strlen(l:line)
  call cursor(line('.'), max([1, l:col + l:diff]))
endfunction

nnoremap <buffer> <silent> <leader>0 :call <SID>SetHeading(0)<CR>
nnoremap <buffer> <silent> <leader>1 :call <SID>SetHeading(1)<CR>
nnoremap <buffer> <silent> <leader>2 :call <SID>SetHeading(2)<CR>
nnoremap <buffer> <silent> <leader>3 :call <SID>SetHeading(3)<CR>
nnoremap <buffer> <silent> <leader>4 :call <SID>SetHeading(4)<CR>
nnoremap <buffer> <silent> <leader>5 :call <SID>SetHeading(5)<CR>
nnoremap <buffer> <silent> <leader>6 :call <SID>SetHeading(6)<CR>

" various implicit behavior when pressing <Enter>
function! s:SmartEnter() abort
  let l:line = getline('.')

  " 1. Empty bullet, checkbox, blockquote, or numbered list -> clear the line
  if l:line =~# '\v^\s*([-*+]\s*(\[[ xX]\])?|>\s*|\d+\.)\s*$'
    return "\<C-u>"

  " 2. Checkbox line with text -> continue with an unchecked checkbox
  elseif l:line =~# '\v^\s*[-*+]\s+\[[ xX]\]\s+.+'
    let l:indent = matchstr(l:line, '^\s*')
    let l:bullet = matchstr(l:line, '\v^\s*\zs[-*+]')
    return "\<CR>\<C-u>" . l:indent . l:bullet . ' [ ] '

  " 3. Numbered list with text -> increment number on the next line
  elseif l:line =~# '\v^\s*\d+\.\s+.+'
    let l:indent = matchstr(l:line, '^\s*')
    let l:num = str2nr(matchstr(l:line, '\v^\s*\zs\d+')) + 1
    return "\<CR>\<C-u>" . l:indent . l:num . '. '

  " 4. Standard bullet or blockquote -> let Vim's formatoptions handle it
  else
    return "\<CR>"
  endif
endfunction

inoremap <buffer> <expr> <CR> <SID>SmartEnter()

" ===============================================================
" AUTOCMDS
" ===============================================================

" build notes
autocmd BufWritePost *note_*.md silent !nohup notes.sh build %:p > /dev/null 2>&1 &
