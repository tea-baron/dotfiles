; extends

((string
  (string_content) @injection.content)
  (#set! injection.language "sql")
  (#match? @injection.content "^[ \t\r\n]*--\\s*sql"))

; Triple-quoted strings whose first line is "#sh" are bash. The whole string
; is injected so f-string {fields} parse as bash words; offset trims the quotes.
((string
  (string_start) @_start
  .
  (string_content) @_tag) @injection.content
  (#lua-match? @_start "^['\"]['\"]['\"]$")
  (#lua-match? @_tag "^%s*#%s*sh%f[%W]")
  (#offset! @injection.content 0 3 0 -3)
  (#set! injection.language "bash")
  (#set! injection.include-children))

((string
  (string_start) @_start
  .
  (string_content) @_tag) @injection.content
  (#lua-match? @_start "^%a['\"]['\"]['\"]$")
  (#lua-match? @_tag "^%s*#%s*sh%f[%W]")
  (#offset! @injection.content 0 4 0 -3)
  (#set! injection.language "bash")
  (#set! injection.include-children))

((string
  (string_start) @_start
  .
  (string_content) @_tag) @injection.content
  (#lua-match? @_start "^%a%a['\"]['\"]['\"]$")
  (#lua-match? @_tag "^%s*#%s*sh%f[%W]")
  (#offset! @injection.content 0 5 0 -3)
  (#set! injection.language "bash")
  (#set! injection.include-children))

; This is for a keyword match - but it gets too noisy.
; ((string
;   (string_content) @injection.content)
;   (#set! injection.language "sql")
;   (#match? @injection.content "^[ \t\r\n]*(SELECT|INSERT|UPDATE|DELETE|WITH|CREATE|ALTER|DROP)>"))
