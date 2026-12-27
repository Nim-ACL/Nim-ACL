" Source once in a trial session, or install after approval.
let s:runner = expand('<sfile>:p:h') . '/stress_preview.py'
function! s:NaclStressPreview() abort
  let l:file = expand('%:p')
  if expand('%:e') !=# 'nim' || !filereadable(l:file)
    echoerr 'Open a saved Nim file first.'
    return
  endif
  if &modified
    echoerr 'Unsaved changes. Save explicitly with :w, then retry ,s.'
    return
  endif
  let l:command = 'python3 ' . shellescape(s:runner) . ' ' . shellescape(l:file)
  if exists('g:nacl_stress_repo')
    let l:command .= ' --repo ' . shellescape(g:nacl_stress_repo)
  endif
  if get(g:, 'nacl_stress_no_open', 0)
    let l:command .= ' --no-open'
  endif
  execute '!' . l:command
  if v:shell_error
    echoerr 'Stress preview failed. See output above.'
  endif
endfunction
command! NaclStressPreview call <SID>NaclStressPreview()
if empty(maparg(',s', 'n'))
  nnoremap <silent> ,s :NaclStressPreview<CR>
else
  echo 'Existing ,s mapping retained. Use :NaclStressPreview.'
endif
