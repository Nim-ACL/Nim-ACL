" Opt-in background AHC batch/tuning runner. Source only when desired.
let s:preview = expand('<sfile>:p:h') . '/preview.py'
let s:job = 0
let s:last = []
let s:log = ''
function! s:Output(job, data, event) abort
  if !empty(s:log)
    call writefile(a:data, s:log, 'a')
  endif
endfunction
function! s:Finished(job, code, event) abort
  let s:job = 0
  if a:code == 0 && filereadable(s:last[3] . '/report.html')
    echom 'AHC report: ' . s:last[3] . '/report.html'
    if !get(g:, 'nacl_ahc_no_open', 0) && executable('open')
      call jobstart(['open', s:last[3] . '/report.html'], {'detach': v:true})
    endif
  else
    echom 'AHC job exited ' . a:code . '; log: ' . s:log
  endif
  let g:nacl_ahc_last_exit = a:code
endfunction
function! s:Launch(mode, config, resume) abort
  if s:job != 0
    echoerr 'An AHC job is already running.'
    return
  endif
  if a:resume
    if empty(s:last)
      echoerr 'No experiment to resume.'
      return
    endif
  else
    if expand('%:e') !=# 'nim' || &modified || !filereadable(expand('%:p'))
      echoerr 'Open and save a Nim file before launching an AHC experiment.'
      return
    endif
    let l:source = expand('%:p')
    let l:config = empty(a:config) ? expand('%:p:r') . '.ahc.json' : fnamemodify(a:config, ':p')
    if !filereadable(l:config)
      echoerr 'Missing sidecar: ' . l:config
      return
    endif
    let l:root = get(g:, 'nacl_ahc_results_dir', expand('~/.local/state/nacl-ahc'))
    call mkdir(l:root, 'p')
    let l:output = l:root . '/' . fnamemodify(tempname(), ':t') . '-' . a:mode . '-' . strftime('%Y%m%d-%H%M%S') . '-' . getpid()
    let s:last = [a:mode, l:source, l:config, l:output]
    let g:nacl_ahc_last_output = l:output
    let s:log = l:output . '.log'
  endif
  let l:command = ['python3', s:preview] + s:last
  if a:resume | call add(l:command, '--resume') | endif
  let g:nacl_ahc_last_exit = -1
  let s:job = jobstart(l:command, {'on_stdout': function('s:Output'), 'on_stderr': function('s:Output'), 'on_exit': function('s:Finished')})
  if s:job <= 0
    let s:job = 0
    echoerr 'Could not start AHC job.'
  else
    echom 'AHC background experiment: ' . s:last[3]
  endif
endfunction
function! s:Stop() abort
  if s:job > 0 | call jobstop(s:job) | endif
endfunction
function! s:Report() abort
  if empty(s:last) || !filereadable(s:last[3] . '/report.html')
    echoerr 'No completed report.'
    return
  endif
  echom s:last[3] . '/report.html'
  if executable('open') | call jobstart(['open', s:last[3] . '/report.html'], {'detach': v:true}) | endif
endfunction
command! -nargs=? -complete=file NaclAhcBatch call <SID>Launch('batch', <q-args>, 0)
command! -nargs=? -complete=file NaclAhcTune call <SID>Launch('run', <q-args>, 0)
command! NaclAhcStop call <SID>Stop()
command! NaclAhcResume call <SID>Launch('', '', 1)
command! NaclAhcReport call <SID>Report()
if empty(maparg(',b','n')) && empty(mapcheck(',b','n'))
  nnoremap <silent> ,b :NaclAhcBatch<CR>
else
  echom 'Existing ,b mapping retained; use :NaclAhcBatch.'
endif
if empty(maparg(',p','n')) && empty(mapcheck(',p','n'))
  nnoremap <silent> ,p :NaclAhcTune<CR>
else
  echom 'Existing ,p mapping retained; use :NaclAhcTune.'
endif
