from kitty.fast_data_types import Screen
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, draw_title

# Kitty provides only the right Powerline cap.
LEFT_CAP, RIGHT_CAP = '', ''

# Cells reserved outside the title.
CHROME = 5
TRAILING = 3


def draw_tab(
    draw_data: DrawData, screen: Screen, tab: TabBarData,
    before: int, max_tab_length: int, index: int, is_last: bool,
    extra_data: ExtraData
) -> int:
    if max_tab_length <= CHROME:
        screen.draw('…')
        return screen.cursor.x

    tab_bg, tab_fg = screen.cursor.bg, screen.cursor.fg
    bar_bg = as_rgb(int(draw_data.default_bg))

    def cap(symbol: str) -> None:
        screen.cursor.bg, screen.cursor.fg = bar_bg, tab_bg
        screen.draw(symbol)
        screen.cursor.bg, screen.cursor.fg = tab_bg, tab_fg

    cap(LEFT_CAP)
    screen.draw(' ')
    draw_title(draw_data, screen, tab, index, max_tab_length - CHROME)
    extra = screen.cursor.x - before - max_tab_length + TRAILING
    if extra > 0:
        screen.cursor.x -= extra + 1
        screen.draw('…')
    screen.draw(' ')
    cap(RIGHT_CAP)

    screen.cursor.bg = bar_bg
    screen.draw(' ')
    screen.cursor.bg, screen.cursor.fg = tab_bg, tab_fg

    return screen.cursor.x
