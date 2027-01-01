set laststatus=2 " show statusline

let g:currentmode = {
    \ 'n'  : 'NORMAL',
    \ 'v'  : 'VISUAL',
    \ 'V'  : 'V-LINE',
    \ ' ' : 'V-BLOCK',
    \ 'i'  : 'INSERT',
    \ 'R'  : 'REPLACE',
    \ 'c'  : 'COMMAND',
    \ 't'  : 'TERMINAL'
    \}

let g:mode_label = get(g:currentmode, mode(), mode())

set statusline= " clear existing statusline

" left side
set statusline+=%#Visual#\ %{g:mode_label}\       " mode
set statusline+=%#Normal#\ %f\                      " relative path to file
set statusline+=%#Normal#\ %m%r%w\                  " flags

" right side
set statusline+=%=                                   " separator
set statusline+=%#Normal#\ %3p%%\                    " file progress
set statusline+=%#Normal#\ %l:%c                     " cursor coordinates
