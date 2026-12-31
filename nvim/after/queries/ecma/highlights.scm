; extends

; Each pattern gives a node the colour VS Code draws for the TextMate scope named above it.
; Priority 101 puts these captures above nvim-treesitter's own, which use the default 100.

; variable.other.readwrite.alias, whatever the case of the name.
; nvim-treesitter colours a capitalised name as @type and a namespace import as @module.
(import_specifier
  name: (identifier) @variable
  (#set! priority 101))

(import_specifier
  alias: (identifier) @variable
  (#set! priority 101))

(import_clause
  (identifier) @variable
  (#set! priority 101))

(namespace_import
  (identifier) @variable
  (#set! priority 101))

(export_specifier
  name: (identifier) @variable
  (#set! priority 101))

(export_specifier
  alias: (identifier) @variable
  (#set! priority 101))

; storage.type.function.arrow
; nvim-treesitter colours the arrow as @punctuation.delimiter, like commas and colons.
(arrow_function
  "=>" @keyword.function
  (#set! priority 101))

; keyword.operator.logical
; nvim-treesitter colours these as @operator, the same as arithmetic operators.
(binary_expression
  operator: [ "&&" "||" "??" ] @keyword.operator
  (#set! priority 101))

(unary_expression
  operator: "!" @keyword.operator
  (#set! priority 101))

; punctuation.definition.template-expression
; nvim-treesitter colours these as @punctuation.special, which other punctuation also uses.
(template_substitution
  [ "${" "}" ] @punctuation.special.template
  (#set! priority 101))

; punctuation.decorator
; nvim-treesitter colours the @ as @attribute, the same as the decorator name.
(decorator
  "@" @punctuation.delimiter
  (#set! priority 101))
