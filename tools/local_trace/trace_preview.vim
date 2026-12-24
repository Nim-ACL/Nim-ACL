" Source explicitly in one Neovim session. No keys or startup settings changed.
function! NaclTraceView(path) abort
  let l:path = fnamemodify(a:path, ':p')
  if !filereadable(l:path)
    echoerr 'Trace HTML is missing: ' . l:path
    return
  endif
  let g:nacl_trace_last = l:path
  echo l:path
  if exists('*jobstart') && executable('open')
    call jobstart(['open', l:path], {'detach': v:true})
  endif
endfunction
command! -nargs=1 -complete=file NaclTraceView call NaclTraceView(<q-args>)
command! NaclTraceLast call NaclTraceView(get(g:, 'nacl_trace_last', ''))
