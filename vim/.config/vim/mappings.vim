" navigation
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" center results
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap J mjJ`j
nnoremap <C-i> <C-i>zz
nnoremap <C-o> <C-o>zz
nnoremap <C-u> <C-u>zz
nnoremap <C-d> <C-d>zz

" easier undos
inoremap , ,<c-g>u
inoremap . .<c-g>u
inoremap [ [<c-g>u
inoremap ! !<c-g>u
inoremap ? ?<c-g>u

" searching
nnoremap <leader>fg :silent grep!<Space>
nnoremap <leader>fG :silent grep! <cword><CR>

" easy saving/quitting
nnoremap <leader>w :w<cr>
nnoremap <leader>q :q<cr>
nnoremap <leader>z :qa<cr>

" rehighlight indentation
vnoremap < <gv
vnoremap > >gv

" rehighlight crementing
vnoremap <C-a> <C-a> gv
vnoremap <C-x> <C-x>gv

" quickfix navigation
nnoremap [Q :cfirst<CR>
nnoremap ]q :cnext<CR>
nnoremap [q :cprev<CR>
nnoremap ]Q :clast<CR>

function! ToggleQuickfix()
    let qf_open = 0
    for win in range(1, winnr('$'))
        if getwinvar(win, '&buftype') == 'quickfix'
            let qf_open = 1
            break
        endif
    endfor
    if qf_open
        cclose
    else
        copen
    endif
endfunction
nnoremap <silent> <leader>tq :call ToggleQuickfix()<CR>

" locationlist navigation
nnoremap [L :lfirst<CR>
nnoremap ]l :lnext<CR>
nnoremap [l :lprev<CR>
nnoremap ]L :llast<CR>

" delete current buffer
nnoremap <leader>bd :bdelete<CR>

" don't move cursor on yank
vnoremap y ygv<ESC>

" use system clipboard
noremap <leader>x "+x
noremap <leader>y "+y
noremap <leader>p "+p
noremap <leader>P "+P

" don't add brackets to jump list
nnoremap { :keepjumps normal! {<CR>
nnoremap } :keepjumps normal! }<CR>
vnoremap { :keepjumps normal! gv{<CR>
vnoremap } :keepjumps normal! gv}<CR>

" toggle relative linenumber
nnoremap <leader>rt :set relativenumber!<CR>

" toggle fold under cursor
nnoremap <Tab> za

" netrw
nnoremap <leader>e :Lexplore!<CR>
