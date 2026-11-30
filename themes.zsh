# dotcom.os color themes
#
# Each theme is ten colors, in this order:
#   bg     window background (used for the Terminal.app profile)
#   fg     normal text       (used for the Terminal.app profile)
#   text   bright text in the banner
#   dim    separators like » and ──
#   user   your name
#   dir    the current folder
#   branch the git branch
#   spark  the ✦
#   arrow  the ➜
#   error  ✖ 404

typeset -ga _dotcom_theme_names=(soft-silver aqua-night tangerine ice lime sunset)

typeset -gA _dotcom_theme_desc=(
  soft-silver 'quiet pastels on late-night navy'
  aqua-night  'bright aqua, tangerine and lime on deep navy'
  tangerine   'warm orange and gold on dark brown'
  ice         'icy cyan and lavender, cool and calm'
  lime        'lime green on neutral graphite'
  sunset      'Y2K hot pink, peach and cyan on purple'
)

typeset -gA _dotcom_theme_data=(
  #            bg      fg      text    dim     user    dir     branch  spark   arrow   error
  soft-silver '#101624 #a9b3c6 #e7ecf5 #56617a #b9c8e6 #8fb3ff #9fd3a8 #e8b4d8 #8fb3ff #f08a8a'
  aqua-night  '#0b1630 #b9c2cf #eef3fb #5d6c88 #3fa9ff #ff9a2e #a6e22e #ff6ac1 #3fa9ff #ff5f57'
  tangerine   '#17110c #d9c8b4 #fff3e2 #7a6450 #ff9a2e #ffd166 #7bdff2 #ff6ac1 #ff9a2e #ff5f57'
  ice         '#0c1822 #b8cad6 #f0f7ff #557080 #7fe7ff #e6f1ff #9be38a #c9a7ff #7fe7ff #ff6b81'
  lime        '#14171b #aeb6bf #eef2f5 #59626d #a6e22e #eef2f5 #3fa9ff #ff9a2e #a6e22e #ff5f57'
  sunset      '#1a1030 #cfc6e6 #ffffff #6e6390 #ff7bd5 #ffb86b #7fe7ff #ffe66d #ff7bd5 #ff5f87'
)

# Fills _dotcom_color from the theme in $DOTCOM_THEME, then applies any
# DOTCOM_COLOR_* overrides on top.
_dotcom_apply_colors() {
  local theme=${DOTCOM_THEME:-soft-silver}
  [[ -n ${_dotcom_theme_data[$theme]} ]] || theme=soft-silver

  local -a v=(${=_dotcom_theme_data[$theme]})
  typeset -gA _dotcom_color=(
    bg     $v[1]
    fg     $v[2]
    text   $v[3]
    dim    $v[4]
    user   $v[5]
    dir    $v[6]
    branch $v[7]
    spark  $v[8]
    arrow  $v[9]
    error  $v[10]
  )

  local role var
  for role in text dim user dir branch spark arrow error; do
    var="DOTCOM_COLOR_${(U)role}"
    [[ -n ${(P)var} ]] && _dotcom_color[$role]=${(P)var}
  done
}
