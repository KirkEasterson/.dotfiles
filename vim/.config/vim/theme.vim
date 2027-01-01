colorscheme basic_dark
syntax on

" terminal cursor shape
let &t_SI = "\e[6 q" " vertical bar in insert mode
let &t_EI = "\e[2 q" " block in normal mode
let &t_Cs = "\e[4:3m" " enable undercurl
let &t_Ce = "\e[4:0m" " set undercurl color

" vertical window separator
set fillchars+=vert:┃
