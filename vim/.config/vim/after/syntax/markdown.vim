silent! syntax clear markdownItalic

" bold: *text*
syntax region slackBold start=/\*/ end=/\*/
hi def slackBold gui=bold cterm=bold

" italic: _text_
syntax region slackItalic start=/_/ end=/_/
hi def slackItalic gui=italic cterm=italic

" strikethrough: ~text~
syntax region slackStrike start=/\~/ end=/\~/
hi def slackStrike gui=strikethrough cterm=strikethrough

