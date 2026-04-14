let g:ale_echo_msg_error_str = 'E'
let g:ale_echo_msg_warning_str = 'W'
let g:ale_echo_msg_format = '[%linter%] %s [%severity%]'

if get(g:, 'use_icons', 0)
  let g:ale_sign_error = ''
  let g:ale_sign_warning = ''
else
  let g:ale_sign_error = 'E'
  let g:ale_sign_warning = 'W'
endif
