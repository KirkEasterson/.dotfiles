function! quickfix#Toggle()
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
