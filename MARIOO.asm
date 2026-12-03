[org 0x0100]

jmp start
;graphics screen is 320   200 pixels
; =====================================================
; MODULE 1: PROGRAM CONSTANTS
; =====================================================

; SCREEN
SCREEN_WIDTH        equ 320
SCREEN_HEIGHT       equ 200
VIDEO_MODE          equ 13h

TEXT_MODE           equ 03h
VIDEO_SEGMENT       equ 0A000h

; TILE SIZE
TILE_WIDTH          equ 16
TILE_HEIGHT         equ 16

LEVEL_WIDTH         equ 60
LEVEL_HEIGHT        equ 12
LEVEL_SIZE          equ LEVEL_WIDTH * LEVEL_HEIGHT

VISIBLE_COLS        equ 20
VISIBLE_ROWS        equ 12

; COLOUR CONSTANTS (DEFAULT VGA PALETTE)
COLOR_BLACK         equ 0
COLOR_BLUE          equ 1
COLOR_GROUND        equ 2
COLOR_HERO          equ 4
COLOR_BRICK         equ 6
COLOR_SKY           equ 9
COLOR_PIPE          equ 10
COLOR_ENEMY         equ 12
COLOR_QUESTION      equ 14
COLOR_COIN          equ 14
COLOR_TEXT          equ 15
COLOR_HUD           equ 0


TRANSPARENT         equ 0

; TILE CODES: APPENDIX A.2
TILE_SKY            equ 0
TILE_GROUND         equ 1
TILE_BRICK          equ 2
TILE_QUESTION_COIN  equ 3
TILE_QUESTION_MUSH  equ 4
TILE_EMPTY          equ 5
TILE_PIPE_TOP_LEFT  equ 6
TILE_PIPE_TOP_RIGHT equ 7
TILE_PIPE_BODY_LEFT equ 8
TILE_PIPE_BODY_RIGHT equ 9
TILE_STAIR          equ 10
TILE_COIN           equ 11
TILE_FLAG           equ 12
TILE_FLAG_ROD       equ 13
TILE_MUSHROOM       equ 14

; KEYBOARD SCAN CODES
KEY_LEFT            equ 4Bh
KEY_RIGHT           equ 4Dh
KEY_UP              equ 48h
KEY_DOWN            equ 50h
KEY_SPACE           equ 39h
KEY_SHIFT           equ 2Ah
KEY_P               equ 19h
KEY_ENTER           equ 1Ch
KEY_ESCAPE          equ 01h

; GAME LIMITS: APPENDIX A.4
STARTING_LIVES      equ 1
MAX_LIVES           equ 99
SMALL_HP            equ 1
SUPER_HP            equ 2

LEVEL_TIME          equ 300
MAX_SCORE           equ 999999
EXTRA_LIFE_COINS    equ 100
MAX_ENEMIES         equ 8

CAMERA_FOLLOW       equ 160
LEVEL_PIXEL_WIDTH   equ LEVEL_WIDTH * TILE_WIDTH   ; 960
MAX_CAMERA          equ LEVEL_PIXEL_WIDTH - SCREEN_WIDTH

FRAMES_PER_SECOND   equ 18
GOOMBA_FLAT_TIME    equ 30
SHELL_GRACE_TIME    equ 8

MAX_HERO_X          equ LEVEL_PIXEL_WIDTH - 16     ; 944
HERO_SPEED          equ 8

mushroom_active: db 0
mushroom_x:      dw 0
mushroom_y:      dw 0
mushroom_vx:     dw 2
mushroom_vy:     dw 0
mushroom_rise:   db 0              ; <<< NEW
level_won:       db 0

popup_coin_active: db 0
popup_coin_x:      dw 0
popup_coin_y:      dw 0
popup_coin_timer:  db 0

; =====================================================
; MODULE 1: HERO VARIABLES
; =====================================================

hero_x:
    dw 32
hero_y:
    dw 144

hero_lives: db STARTING_LIVES
hero_hp: db SMALL_HP

hero_velocity_x: dw 0
hero_velocity_y: dw 0

hero_on_ground: db 1
hero_direction: db 0
hero_state: db 0
hero_anim_frame: db 0

; =====================================================
; SPRITE DRAWING VARIABLES
; =====================================================

sprite_x:
    dw 0

sprite_y:
    dw 0

sprite_width:
    dw 0

sprite_height:
    dw 0

sprite_row:
    dw 0

sprite_col:
    dw 0

sprite_color:
    dw 0

; =====================================================
; MODULE 1: ENEMY VARIABLES
; Enemies are stored separately from the level map.
; =====================================================

enemy_count:
    dw 6

; First four are Goombas, last two are Koopas.
enemy_type:
    db 0,0,0,0,1,1

enemy_x:
    dw 160,272,416,704,496,768

enemy_y:
    dw 144,144,144,144,144,144


; =====================================================
; MODULE 1: SCORE AND CLOCK VARIABLES
; =====================================================

score_low:
    dw 0

score_high:
    dw 0

coins:
    dw 0

game_clock:
    dw LEVEL_TIME

game_status:
    db 0

game_paused:
    db 0

mario_dying:
    db 0

interrupts_installed:
    db 0

; =====================================================
; MODULE 1: KEY VARIABLES
; =====================================================

key_pressed:
    db 0

key_state:
    times 128 db 0

old_keyboard:
    dw 0,0

extended_key:
    db 0

old_timer:
    dw 0,0

game_ticks:
    dw 0

last_tick:
    dw 0

second_ticks:
    dw 0

blink_divider:
    db 0

blink_state:
    db 0
;=============================
; MODULE 5: FRAME BUFFER
;=============================

frame_buffer_segment:
    dw 0

FRAME_BUFFER_SIZE       equ 64000
FRAME_BUFFER_PARAGRAPHS equ 0FA0h
STACK_SIZE              equ 512
program_stack:
    times STACK_SIZE db 0

program_stack_top:
;============================
; MODULE 6: CAMERA
;============================
camera_x:
    dw 0

hero_screen_x:
    dw 0

map_start_col:
    dw 0

camera_offset:
    dw 0

; Used by FillRect for clipping

rect_x:
    dw 0
; =====================================================
; MODULE 3: MAP VARIABLES
; =====================================================

camera_col:
    dw 0

map_row:
    dw 0

map_col:
    dw 0

tile_code_temp:
    dw 0

tile_color:
    dw 0

test_x:
    dw 10

test_index:
    dw 0


; =====================================================
; MODULE 3: ORIGINAL LEVEL MAP
;
; 60 columns x 12 rows
; One byte per tile.
;
; Row 0 = HUD
; Rows 10 and 11 = ground
; Two pits, each 3 tiles wide.
; =====================================================

original_map:

; ROW 0
times 60 db TILE_SKY

; ROW 1
times 60 db TILE_SKY

; ROW 2
times 60 db TILE_SKY

; ROW 3
times 25 db TILE_SKY
db TILE_QUESTION_MUSH
times 4 db TILE_SKY
db TILE_QUESTION_MUSH
times 29 db TILE_SKY

; ROW 4
times 13 db TILE_SKY
db TILE_QUESTION_COIN
times 2 db TILE_BRICK
db TILE_QUESTION_MUSH
times 11 db TILE_SKY
times 4 db TILE_COIN
times 9 db TILE_SKY
db TILE_SKY
times 16 db TILE_SKY
db TILE_FLAG
db TILE_SKY

; ROW 5
times 10 db TILE_SKY
db TILE_BRICK
db TILE_QUESTION_COIN
times 4 db TILE_BRICK
times 8 db TILE_SKY
db TILE_COIN
db TILE_SKY
db TILE_COIN
times 13 db TILE_SKY
times 3 db TILE_BRICK
times 15 db TILE_SKY
db TILE_FLAG_ROD
db TILE_SKY

; ROW 6
times 20 db TILE_SKY
times 4 db TILE_COIN
times 11 db TILE_SKY
times 3 db TILE_COIN
times 14 db TILE_SKY
db TILE_STAIR
db TILE_COIN
times 4 db TILE_SKY
db TILE_FLAG_ROD
db TILE_SKY

; ROW 7
times 8 db TILE_SKY
times 3 db TILE_COIN
times 23 db TILE_SKY
db TILE_PIPE_TOP_LEFT
db TILE_PIPE_TOP_RIGHT
times 6 db TILE_SKY
db TILE_COIN
times 9 db TILE_SKY
db TILE_STAIR
times 5 db TILE_SKY
db TILE_FLAG_ROD
db TILE_SKY

; ROW 8
times 5 db TILE_SKY
times 3 db TILE_COIN
times 10 db TILE_SKY
db TILE_PIPE_TOP_LEFT
db TILE_PIPE_TOP_RIGHT
times 14 db TILE_SKY
db TILE_PIPE_BODY_LEFT
db TILE_PIPE_BODY_RIGHT
times 15 db TILE_SKY
db TILE_STAIR
times 6 db TILE_SKY
db TILE_FLAG_ROD
db TILE_SKY

; ROW 9
times 18 db TILE_SKY
db TILE_PIPE_BODY_LEFT
db TILE_PIPE_BODY_RIGHT
times 14 db TILE_SKY
db TILE_PIPE_BODY_LEFT
db TILE_PIPE_BODY_RIGHT
times 14 db TILE_SKY
db TILE_STAIR
times 7 db TILE_SKY
db TILE_FLAG_ROD
db TILE_SKY

; ROW 10
times 22 db TILE_GROUND
times 3 db TILE_SKY
times 15 db TILE_GROUND
times 3 db TILE_SKY
times 17 db TILE_GROUND

; ROW 11
times 22 db TILE_GROUND
times 3 db TILE_SKY
times 15 db TILE_GROUND
times 3 db TILE_SKY
times 17 db TILE_GROUND

; =====================================================
; MODULE 4: SPRITE DATA
; =====================================================

SPRITE_NORMAL equ 0
SPRITE_MIRROR equ 1
SPRITE_BLINK  equ 2
SPRITE_HALF   equ 4

Mario_Stand:
    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0

Mario_Run:

    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0

Mario_Jump:

    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0

SuperMario_Stand:
    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0

SuperMario_Run:
    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0

SuperMario_Jump:
    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,0,4,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,4,4,4,4,4,4,4,4,4,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,0,6,6,6,14,14,6,14,0,0,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,14,14,14,6,14,14,14,0,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,14,6,6,14,14,14,6,14,14,14,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,6,6,14,14,14,14,6,6,6,6,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,1,4,4,4,0,0,0,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,0,4,4,4,1,4,4,1,4,4,4,0,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,4,4,4,4,1,1,1,1,4,4,4,4,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,4,1,14,1,1,14,1,4,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,14,14,14,1,1,1,1,1,1,14,14,14,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,14,1,1,1,1,1,1,1,1,14,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,0,1,1,1,0,0,1,1,1,0,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,0,6,6,6,0,0,0,0,6,6,6,0,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0
    db 0,0,6,6,6,6,0,0,0,0,6,6,6,6,0,0

Goomba_Walk:
    db 0,0,0,0,0,0,16,16,16,16,0,0,0,0,0,0
    db 0,0,0,0,16,16,6,6,6,6,16,16,0,0,0,0
    db 0,0,0,16,6,6,6,6,6,6,6,6,16,0,0,0
    db 0,0,16,6,6,6,6,6,6,6,6,6,6,16,0,0
    db 0,16,6,6,15,15,6,6,6,6,15,15,6,6,16,0
    db 0,6,6,6,15,16,6,6,6,6,16,15,6,6,6,0
    db 0,6,6,6,15,16,6,6,6,6,16,15,6,6,6,0
    db 6,6,6,6,15,15,6,6,6,6,15,15,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0
    db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
    db 0,0,14,14,14,15,15,15,15,15,15,14,14,14,0,0
    db 0,0,16,16,16,14,14,14,14,14,14,16,16,16,0,0
    db 0,16,16,16,16,16,0,0,0,0,16,16,16,16,16,0
    db 0,16,16,16,16,16,0,0,0,0,16,16,16,16,16,0
    db 0,0,16,16,16,0,0,0,0,0,0,16,16,16,0,0

Goomba_Flat:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,16,6,6,6,6,6,6,16,0,0,0,0
    db 0,0,16,6,6,15,16,6,6,16,15,6,6,16,0,0
    db 0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0
    db 0,0,14,14,14,14,14,14,14,14,14,14,14,14,0,0
    db 0,0,16,16,16,16,0,0,0,0,16,16,16,16,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

Ground_Block:
    db 10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10
    db 10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10
    db 10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10
    db 10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10
    db 2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,8,6,6,6,6,6,6,8,6,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,6,6,8,6,6,6,6,6,6,8,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6

Brick_Block:
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16
    db 12,12,12,12,12,12,12,16,4,4,4,4,4,4,4,4
    db 4,4,4,4,4,4,4,16,4,4,4,4,4,4,4,4
    db 4,4,4,4,4,4,4,16,4,4,4,4,4,4,4,4
    db 4,4,4,4,4,4,4,16,4,4,4,4,4,4,4,4
    db 4,4,4,4,4,4,4,16,4,4,4,4,4,4,4,4
    db 4,4,4,4,4,4,4,16,4,4,4,4,4,4,4,4
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16
    db 4,4,4,16,4,4,4,4,4,4,4,16,4,4,4,4
    db 4,4,4,16,4,4,4,4,4,4,4,16,4,4,4,4
    db 4,4,4,16,4,4,4,4,4,4,4,16,4,4,4,4
    db 4,4,4,16,4,4,4,4,4,4,4,16,4,4,4,4
    db 4,4,4,16,4,4,4,4,4,4,4,16,4,4,4,4
    db 4,4,4,16,4,4,4,4,4,4,4,16,4,4,4,4
    db 4,4,4,16,4,4,4,4,4,4,4,16,4,4,4,4
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16

Koopa_Walk:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,14,14,14,0,0,0,0,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,0,0,0,0,0,0
    db 0,0,0,0,0,14,15,16,14,14,0,0,0,0,0,0
    db 0,0,0,0,0,14,14,14,14,14,0,0,0,0,0,0
    db 0,0,0,0,0,0,14,14,14,0,0,0,0,0,0,0
    db 0,0,0,0,2,2,2,2,2,2,2,0,0,0,0,0
    db 0,0,0,2,2,10,10,2,2,10,10,2,2,0,0,0
    db 0,0,2,2,10,10,10,2,2,10,10,10,2,2,0,0
    db 0,0,2,2,2,10,10,2,2,2,10,10,2,2,0,0
    db 0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0
    db 0,0,15,15,2,2,2,2,2,2,2,2,15,15,0,0
    db 0,0,0,15,15,15,15,15,15,15,15,15,15,0,0,0
    db 0,0,0,14,14,0,14,14,14,14,0,14,14,0,0,0
    db 0,0,14,14,14,0,14,14,14,14,0,14,14,14,0,0

Shell:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,2,2,2,2,2,2,2,0,0,0,0,0
    db 0,0,0,2,2,10,10,2,2,10,10,2,2,0,0,0
    db 0,0,2,2,10,10,10,2,2,10,10,10,2,2,0,0
    db 0,0,2,2,2,10,10,2,2,2,10,10,2,2,0,0
    db 0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0
    db 0,0,15,15,2,2,2,2,2,2,2,2,15,15,0,0
    db 0,15,15,15,15,15,15,15,15,15,15,15,15,15,15,0
    db 0,15,15,16,15,15,15,15,15,15,15,15,16,15,15,0
    db 0,0,15,15,15,15,15,15,15,15,15,15,15,15,0,0
    db 0,0,0,15,15,15,15,15,15,15,15,15,15,0,0,0

Question_Block:
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
    db 6,14,14,14,14,14,14,14,14,14,14,14,14,14,14,6
    db 6,14,6,14,14,14,14,14,14,14,14,14,14,6,14,6
    db 6,14,14,14,14,14,15,15,15,15,14,14,14,14,14,6
    db 6,14,14,14,14,15,15,14,14,15,15,14,14,14,14,6
    db 6,14,14,14,14,14,14,14,14,15,15,14,14,14,14,6
    db 6,14,14,14,14,14,14,14,15,15,14,14,14,14,14,6
    db 6,14,14,14,14,14,14,15,15,14,14,14,14,14,14,6
    db 6,14,14,14,14,14,14,14,14,14,14,14,14,14,14,6
    db 6,14,14,14,14,14,14,15,15,14,14,14,14,14,14,6
    db 6,14,14,14,14,14,14,15,15,14,14,14,14,14,14,6
    db 6,14,14,14,14,14,14,14,14,14,14,14,14,14,14,6
    db 6,14,14,14,14,14,14,14,14,14,14,14,14,14,14,6
    db 6,14,6,14,14,14,14,14,14,14,14,14,14,6,14,6
    db 6,14,14,14,14,14,14,14,14,14,14,14,14,14,14,6
    db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6

Empty_Block:
    db 8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,8,6,6,6,6,6,6,6,6,6,6,8,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,6,8,6,6,6,6,6,6,6,6,6,6,8,6,8
    db 8,6,6,6,6,6,6,6,6,6,6,6,6,6,6,8
    db 8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
Mushroom:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,4,4,4,4,0,0,0,0,0,0
    db 0,0,0,0,4,4,15,15,15,15,4,4,0,0,0,0
    db 0,0,0,4,15,15,15,15,15,15,15,15,4,0,0,0
    db 0,0,4,4,15,15,15,4,4,15,15,15,4,4,0,0
    db 0,4,4,4,15,15,4,4,4,4,15,15,4,4,4,0
    db 0,4,4,4,4,4,4,4,4,4,4,4,4,4,4,0
    db 4,4,15,15,4,4,4,4,4,4,4,4,15,15,4,4
    db 4,15,15,15,15,4,4,4,4,4,4,15,15,15,15,4
    db 4,15,15,15,15,4,4,4,4,4,4,15,15,15,15,4
    db 4,4,15,15,4,4,4,4,4,4,4,4,15,15,4,4
    db 4,4,15,15,4,4,4,4,4,4,4,4,15,15,4,4
    db 0,14,14,14,14,14,14,14,14,14,14,14,14,14,14,0
    db 0,0,14,14,16,14,14,14,14,14,14,16,14,14,0,0
    db 0,0,14,14,16,14,14,14,14,14,14,16,14,14,0,0
    db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
Coin:
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,6,6,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,6,14,14,6,0,0,0,0,0,0
    db 0,0,0,0,0,6,14,14,14,14,6,0,0,0,0,0
    db 0,0,0,0,0,6,14,15,15,14,6,0,0,0,0,0
    db 0,0,0,0,6,14,14,15,15,14,14,6,0,0,0,0
    db 0,0,0,0,6,14,14,15,15,14,14,6,0,0,0,0
    db 0,0,0,0,6,14,14,15,15,14,14,6,0,0,0,0
    db 0,0,0,0,6,14,14,15,15,14,14,6,0,0,0,0
    db 0,0,0,0,6,14,14,15,15,14,14,6,0,0,0,0
    db 0,0,0,0,6,14,14,15,15,14,14,6,0,0,0,0
    db 0,0,0,0,0,6,14,15,15,14,6,0,0,0,0,0
    db 0,0,0,0,0,6,14,14,14,14,6,0,0,0,0,0
    db 0,0,0,0,0,0,6,14,14,6,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,6,6,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

Flag_Pole:
    db 0,0,0,0,0,0,0,0,0,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,2,10,10,2,0,0,0,0
    db 0,0,0,0,0,0,0,2,10,10,10,10,2,0,0,0
    db 0,0,0,0,0,0,0,2,10,10,10,10,2,0,0,0
    db 0,0,0,0,0,0,0,0,2,10,10,2,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,2,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,2,2,15,2,2,0,0,0,0,0
    db 0,0,0,0,2,2,15,15,15,2,2,0,0,0,0,0
    db 0,0,2,2,15,15,15,15,15,2,2,0,0,0,0,0
    db 0,0,0,0,2,2,15,15,15,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,2,2,15,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,2,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,2,2,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,2,2,0,0,0,0,0

Flag_Rod:
    times 16 db 0,0,0,0,0,0,0,0,0,2,2,0,0,0,0,0

Stair_Block:
    db 14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 14,6,6,6,6,6,6,6,6,6,6,6,6,6,6,16
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16

Pipe_Top_Left:
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,2
    times 14 db 16,2,10,10,10,2,2,2,2,2,2,2,2,2,2,2
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,2

Pipe_Top_Right:
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16
    times 14 db 16,2,2,2,2,2,2,2,2,2,2,2,2,2,2,16
    db 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16

Pipe_Body_Left:
    times 16 db 0,0,16,2,10,10,10,2,2,2,2,2,2,2,2,2

Pipe_Body_Right:
    times 16 db 16,2,2,2,2,2,2,2,2,2,2,2,2,16,0,0

; =====================================================
; MODULE 3: WORKING MAP
; This map can be changed during gameplay.
; =====================================================

working_map:
    times LEVEL_SIZE db TILE_SKY


; =====================================================
; MODULE 2: PUTPIXEL
;
; Inputs:
;   [BP+4] = x
;   [BP+6] = y
;   [BP+8] = colour
;
; Offset = y*320 + x
; y*320 = y*256 + y*64
;each row contains 320 pixels
; =====================================================

PutPixel:

    push bp
    mov bp,sp

    push ax
    push bx
    push di
    push es

    ; Check x annd y are in screen boundaries

    mov bx,[bp+4]
    cmp bx,SCREEN_WIDTH
    jae PP_Done

    mov bx,[bp+6]
    cmp bx,SCREEN_HEIGHT
    jae PP_Done

    ; Calculate y*256

    mov di,bx
    shl di,8

    ; Calculate y*64

    mov ax,bx
    shl ax,6

    ; Add y*256 + y*64

    add di,ax

    ; Add x

    add di,[bp+4]

    ; Draw pixel

    mov ax,[frame_buffer_segment]
    mov es,ax

    mov al,[bp+8]; color
    mov [es:di],al

PP_Done:

    pop es
    pop di
    pop bx
    pop ax

    pop bp
    ret 6


; =====================================================
; MODULE 2: FILLRECT
;
; Inputs:
;   [BP+4]  = x
;   [BP+6]  = y
;   [BP+8]  = width
;   [BP+10] = height
;   [BP+12] = colour
;
; Uses REP STOSB to fill each row.
; Clips rectangles at screen boundaries.
; =====================================================

FillRect:

    push bp
    mov bp,sp

    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    ; Check starting X

    mov ax,[bp+4]
    cmp ax,SCREEN_WIDTH
    jae FR_Done

    ; Check starting Y

    mov si,[bp+6]
    cmp si,SCREEN_HEIGHT
    jae FR_Done

    ; Load width and height

    mov bx,[bp+8]
    mov dx,[bp+10]

    cmp bx,0
    je FR_Done

    cmp dx,0
    je FR_Done

    ; Clip width

    mov cx,SCREEN_WIDTH
    sub cx,ax

    cmp bx,cx
    jbe FR_WidthOK

    mov bx,cx

FR_WidthOK:

    ; Clip height

    mov cx,SCREEN_HEIGHT
    sub cx,si

    cmp dx,cx
    jbe FR_HeightOK

    mov dx,cx

FR_HeightOK:

    mov ax,[frame_buffer_segment]
    mov es,ax

    cld

FR_RowLoop:

    ; Calculate current row offset:
    ; y*256 + y*64 + x

    mov di,si
    shl di,8

    mov ax,si
    shl ax,6

    add di,ax
    add di,[bp+4]

    ; Fill current row

    mov cx,bx
    mov al,[bp+12]

    rep stosb

    ; Next row

    inc si
    dec dx

    jnz FR_RowLoop

FR_Done:

    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    pop bp
    ret 10

; =====================================================
; MODULE 3: DRAWTILE
;
; Inputs:
;   [BP+4] = tile code
;   [BP+6] = pixel X
;   [BP+8] = pixel Y
;
; Draws one 16x16 tile.
; =====================================================

DrawTile:
    push bp
    mov bp,sp

    push ax
    push cx

    mov ax,[bp+4]

    cmp ax,TILE_SKY
jne DT_NotSky
    jmp DT_FillSky
DT_NotSky:
    cmp ax,TILE_GROUND
    je DT_Ground

    cmp ax,TILE_BRICK
    je DT_Brick

    cmp ax,TILE_QUESTION_COIN
    je DT_Question

    cmp ax,TILE_QUESTION_MUSH
    je DT_Question

    cmp ax,TILE_EMPTY
    je DT_Empty

    cmp ax,TILE_PIPE_TOP_LEFT
    je DT_PipeTopL

    cmp ax,TILE_PIPE_TOP_RIGHT
    je DT_PipeTopR

    cmp ax,TILE_PIPE_BODY_LEFT
    je DT_PipeBodyL

    cmp ax,TILE_PIPE_BODY_RIGHT
    je DT_PipeBodyR

    cmp ax,TILE_STAIR
    je DT_Stair

    cmp ax,TILE_COIN
    je DT_Coin

    cmp ax,TILE_FLAG
    je DT_Flag
    
    cmp ax,TILE_MUSHROOM
    je DT_Mushroom

cmp ax,TILE_FLAG_ROD
je DT_FlagRod
    jmp DT_FillSky

DT_Ground:
    mov ax,Ground_Block
    jmp DT_DrawOpaque

DT_Brick:
    mov ax,Brick_Block
    jmp DT_DrawOpaque

DT_Question:
    mov ax,Question_Block
    jmp DT_DrawOpaque

DT_Empty:
    mov ax,Empty_Block
    jmp DT_DrawOpaque

DT_Stair:
    mov ax,Stair_Block
    jmp DT_DrawOpaque

DT_PipeTopL:
    mov ax,Pipe_Top_Left
    jmp DT_DrawOpaque

DT_PipeTopR:
    mov ax,Pipe_Top_Right
    jmp DT_DrawOpaque

DT_PipeBodyL:
    mov ax,Pipe_Body_Left
    jmp DT_DrawWithSky

DT_PipeBodyR:
    mov ax,Pipe_Body_Right
    jmp DT_DrawWithSky

DT_Coin:
    mov ax,Coin
    jmp DT_DrawWithSky

DT_Flag:
    mov ax,Flag_Pole
    jmp DT_DrawWithSky

DT_FlagRod:
mov ax,Flag_Rod
jmp DT_DrawWithSky

DT_Mushroom:
mov ax,Mushroom
jmp DT_DrawWithSky

DT_DrawOpaque:
    push word SPRITE_NORMAL
    push ax
    push word [bp+8]
    push word [bp+6]
    call DrawSprite
    jmp DT_Done

DT_DrawWithSky:
    push ax
    call DT_FillSkyHelper
    pop ax
    push word SPRITE_NORMAL
    push ax
    push word [bp+8]
    push word [bp+6]
    call DrawSprite
    jmp DT_Done

DT_FillSky:
    call DT_FillSkyHelper

DT_Done:
    pop cx
    pop ax
    pop bp
    ret 6

DT_FillSkyHelper:
    mov ax,[bp+6]
    mov cx,TILE_WIDTH
    cmp ax,0
    jge DT_XOK
    add cx,ax
    xor ax,ax
DT_XOK:
    cmp cx,0
    jle DT_SkySkip
    push word COLOR_SKY
    push word TILE_HEIGHT
    push cx
    push word [bp+8]
    push ax
    call FillRect
DT_SkySkip:
    ret
; =====================================================
; MODULE 3: DRAWMAP
;
; Draws the visible 20-column window.
; camera_col determines the starting map column.
;
; 12 rows x 20 columns.
; =====================================================

DrawMap:

    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov word [map_row],0

DM_Outer:
    cmp word [map_row],VISIBLE_ROWS
    jae DM_Done
    mov word [map_col],0

DM_Inner:
    cmp word [map_col],VISIBLE_COLS+1     ; 20 columns + 1 partial
    jae DM_NextRow

    mov ax,[map_start_col]
    add ax,[map_col]
    cmp ax,LEVEL_WIDTH                    ; past the end of the level
    jae DM_SkipTile
    mov si,ax

    mov ax,[map_row]
    mov bx,LEVEL_WIDTH
    mul bx
    add si,ax                             ; index = row*60 + column

    xor ax,ax
    mov al,[working_map+si]
    mov [tile_code_temp],ax

    mov ax,[map_row]                      ; pixel Y
    shl ax,4
    push ax

    mov ax,[map_col]                      ; pixel X = col*16 - (camera_x mod 16)
    shl ax,4
    sub ax,[camera_offset]
    push ax

    push word [tile_code_temp]
    call DrawTile

DM_SkipTile:
    inc word [map_col]

    jmp DM_Inner

DM_NextRow:

    inc word [map_row]

    jmp DM_Outer

DM_Done:

    ; Bottom 8 pixels stay black.

    push word COLOR_BLACK
    push word 8
    push word SCREEN_WIDTH
    push word 192
    push word 0
    call FillRect

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    ret


; =====================================================
; MODULE 3: GETTILE
;
; Inputs:
;   [BP+4] = pixel X
;   [BP+6] = pixel Y
;
; Output:
;   AL = tile code
;
; Converts pixel position to tile position.
;
; Column = X / 16
; Row    = Y / 16
; Index  = Row*60 + Column
; =====================================================

GetTile:

    push bp
    mov bp,sp

    push bx
    push cx
    push dx
    push si
    push ds

    push cs
    pop ds

    ; Check X boundary

    mov ax,[bp+4]

    cmp ax,960
    jae GT_Invalid

    ; Check Y boundary

    mov ax,[bp+6]

    cmp ax,192
    jae GT_Invalid

    ; Column = X / 16

    mov ax,[bp+4]
    shr ax,4

    mov cx,ax

    ; Row = Y / 16

    mov ax,[bp+6]
    shr ax,4

    mov dx,ax

    ; Index = row*60 + column

    mov ax,dx
    mov bx,LEVEL_WIDTH
    mul bx

    add ax,cx

    mov si,ax

    ; Return tile code in AL

    mov al,[working_map+si]

    jmp GT_Exit

GT_Invalid:

   mov al,0xFF
GT_Exit:

    pop ds
    pop si
    pop dx
    pop cx
    pop bx

    pop bp
    ret 4


; =====================================================
; MODULE 3: RESETMAP
;
; Copies original map into working map.
; Uses REP MOVSB.
;
; =====================================================

ResetMap:

    push ax
    push cx
    push si
    push di
    push ds
    push es

    ; Both maps belong to our program segment.

    push cs
    pop ds

    push cs
    pop es

    mov si,original_map
    mov di,working_map

    mov cx,LEVEL_SIZE

    cld
    rep movsb

    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop ax

    ret
; =====================================================
; MODULE 4: DRAWSPRITE
;
; [BP+4]  = X-coordinate
; [BP+6]  = Y-coordinate
; [BP+8]  = Sprite address
; [BP+10] = Flags
;
; FLAGS:
; 0 = Normal
; 1 = Mirror
; 2 = Blink
; 4 = Half transparency
; =====================================================
DrawSprite:
    mov word [sprite_height],16
    jmp DrawSpriteCommon

DrawTallSprite:
    mov word [sprite_height],32

DrawSpriteCommon:

    push bp
    mov bp,sp

    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov di,[bp+4]
    mov dx,[bp+6]
    mov si,[bp+8]

    mov [sprite_x],di
    mov [sprite_y],dx

    ; Check blinking flag

    test word [bp+10],SPRITE_BLINK
    jz DS_Start

    cmp byte [blink_state],1
    je DS_Done

DS_Start:

    mov bx,0

SpriteRow:

    cmp bx,[sprite_height]
    je DS_Done

    mov cx,0

SpriteColumn:

    cmp cx,16
    je NextSpriteRow

    ; Check half transparency

    test word [bp+10],SPRITE_HALF
    jz DS_GetPixel
;BX = current row
;CX = current column
    mov ax,bx
    add ax,cx
    test al,1
    jnz SkipPixel

DS_GetPixel:

    ; Calculate sprite pixel address

    mov ax,cx

    ; Check mirror flag

    test word [bp+10],SPRITE_MIRROR
    jz DS_Normal

    mov ax,15
    sub ax,cx

DS_Normal:

    ; Offset = row*16 + column

    push bx
    mov bx,bx
    shl bx,4
    add bx,ax

    mov al,[si+bx]

    pop bx

    ; Skip transparent pixel

    cmp al,0
    je SkipPixel

    ; Calculate screen X

    mov di,[sprite_x]
    add di,cx

    ; Calculate screen Y

    mov dx,[sprite_y]
    add dx,bx

    ; Check left boundary

    cmp di,0
    jl SkipPixel

    ; Check right boundary

    cmp di,SCREEN_WIDTH
    jge SkipPixel

    ; Check top boundary

    cmp dx,0
    jl SkipPixel

    ; Check bottom boundary

    cmp dx,SCREEN_HEIGHT
    jge SkipPixel

    ; Draw pixel

    xor ah,ah

    push ax
    push dx
    push di

    call PutPixel

SkipPixel:

    inc cx
    jmp SpriteColumn

NextSpriteRow:

    inc bx
    jmp SpriteRow

DS_Done:

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    pop bp

    ret 8

; Clear the whole frame buffer with REP STOSW
ClearBuffer:

    push ax
    push cx
    push di
    push es
    pushf

    mov ax,[frame_buffer_segment]
    mov es,ax

    xor di,di
    xor ax,ax

    mov cx,FRAME_BUFFER_SIZE/2

    cld
    rep stosw

    popf
    pop es
    pop di
    pop cx
    pop ax

    ret; Copy the frame buffer to video memory with REP MOVSW

PresentFrame:

    push ax
    push cx
    push dx
    push si
    push di
    push ds
    push es
    pushf

    ; Wait for vertical retrace

    mov dx,3DAh

PF_Wait1:

    in al,dx
    test al,8
    jnz PF_Wait1

PF_Wait2:

    in al,dx
    test al,8
    jz PF_Wait2

    ; Source = frame buffer

    mov ax,[frame_buffer_segment]
    mov ds,ax

    ; Destination = VGA memory

    mov ax,VIDEO_SEGMENT
    mov es,ax

    xor si,si
    xor di,di

    ; Copy 32000 words = 64000 bytes

    mov cx,FRAME_BUFFER_SIZE/2

    cld
    rep movsw

    popf
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop ax

    ret
; =====================================================
; MODULE 5: ALLOCATE FRAME BUFFER
; =====================================================
AllocateFrameBuffer:

    push ax
    push bx
    push cx
    push es

    ; Calculate required program memory paragraphs

    mov ax,program_end
    add ax,15

    mov cl,4
    shr ax,cl

    ; Shrink the original DOS memory block

    mov bx,ax

    push cs
    pop es

    mov ah,4Ah
    int 21h

    jc AF_Failed

    ; Allocate second memory block for frame buffer

    mov bx,FRAME_BUFFER_PARAGRAPHS
    mov ah,48h
    int 21h

    jc AF_Failed

    ; Save allocated segment

    mov [frame_buffer_segment],ax

    pop es
    pop cx
    pop bx
    pop ax

    clc
    ret

AF_Failed:

    pop es
    pop cx
    pop bx
    pop ax

    stc
    ret
; =====================================================
; MODULE 6: CAMERA
; =====================================================

ResetCamera:

    push ax

    mov word [camera_x],0
    mov word [map_start_col],0
    mov word [camera_offset],0

    mov word [hero_x],32
    mov word [hero_velocity_x],0

    mov word [hero_screen_x],32

    pop ax
    ret

UpdateCamera:

    push ax

    ; Clamp Mario at the right end of the level

    cmp word [hero_x],MAX_HERO_X
    jbe UC_RightOK

    mov word [hero_x],MAX_HERO_X

UC_RightOK:

    ; Prevent Mario from going behind the camera

    mov ax,[hero_x]

    cmp ax,[camera_x]
    jae UC_LeftOK

    mov ax,[camera_x]

    mov [hero_x],ax
    mov word [hero_velocity_x],0

UC_LeftOK:

    ; Calculate Mario's current screen position

    sub ax,[camera_x]

    ; Keep camera still until Mario passes x = 160

    cmp ax,CAMERA_FOLLOW
    jbe UC_Derived

    ; New camera position = Mario world X - 160

    mov ax,[hero_x]

    sub ax,CAMERA_FOLLOW

    ; Clamp camera at the end of the level

    cmp ax,MAX_CAMERA
    jbe UC_NotAbove

    mov ax,MAX_CAMERA

UC_NotAbove:

    ; Camera must never move backwards

    cmp ax,[camera_x]
    jbe UC_Derived

    mov [camera_x],ax

UC_Derived:

    ; hero_screen_x = hero_x - camera_x

    mov ax,[hero_x]

    sub ax,[camera_x]

    mov [hero_screen_x],ax

    ; map_start_col = camera_x / 16

    mov ax,[camera_x]

    shr ax,4

    mov [map_start_col],ax

    ; camera_offset = camera_x MOD 16

    mov ax,[camera_x]

    and ax,15

    mov [camera_offset],ax

    pop ax
    ret

; Input:
; AX = world X

; Output:
; AX = screen X
; CF = 0 if visible
; CF = 1 if outside the screen

EntityScreenX:

    sub ax,[camera_x]

    ; Entity is completely to the left

    cmp ax,-16
    jle ESX_No

    ; Entity is to the right

    cmp ax,SCREEN_WIDTH
    jge ESX_No

    clc
    ret

ESX_No:

    stc
    ret
; =====================================================
; MODULE 7: KEYBOARD
; =====================================================

InstallKeyboard:

    push ax
    push bx
    push dx
    push ds
    push es

    push cs
    pop ds

    ; Get original INT 09h vector

    mov ax,3509h
    int 21h

    mov [old_keyboard],bx
    mov [old_keyboard+2],es

    ; Install our keyboard handler

    mov dx,KeyboardISR
    mov ax,2509h
    int 21h

    pop es
    pop ds
    pop dx
    pop bx
    pop ax

    ret

KeyboardISR:

    push ax
    push bx
    push si

    ; Read scan code

    in al,60h
    mov bl,al

    ; Acknowledge keyboard controller

    in al,61h
    mov ah,al

    or al,80h
    out 61h,al

    mov al,ah
    out 61h,al

    ; Check extended-key prefix

    cmp bl,0E0h
    jne KI_Process

    mov byte [cs:extended_key],1

    jmp KI_End

KI_Process:

    mov al,bl
    and al,7Fh

    cmp byte [cs:extended_key],0

    ; Reset extended-key indicator

    mov byte [cs:extended_key],0

    je KI_Decode

    ; Ignore fake shift codes

    cmp al,2Ah
    je KI_End

    cmp al,36h
    je KI_End

KI_Decode:

    ; Check whether this is a release code

    test bl,80h
    jnz KI_Release

    ; Key pressed

    mov al,1

    jmp KI_Store

KI_Release:

    ; Remove release bit

    and bl,7Fh

    ; Key released

    mov al,0

KI_Store:

    ; Convert scan code into array index

    xor bh,bh

    mov si,bx
; Toggle pause once on initial KEY_P press (ignore auto-repeat)
    cmp al,1
    jne KI_WriteState
    cmp si,KEY_P
    jne KI_WriteState
    cmp byte [cs:key_state+KEY_P],0
    jne KI_WriteState
    cmp byte [cs:level_won],0
    jne KI_WriteState
    cmp byte [cs:mario_dying],0
    jne KI_WriteState
    xor byte [cs:game_paused],1
   

KI_WriteState:
    mov [cs:key_state+si],al

KI_End:

    ; Send EOI to master PIC

    mov al,20h
    out 20h,al

    pop si
    pop bx
    pop ax

    iret


; =====================================================
; MODULE 8: TIME
; =====================================================

InstallTimer:

    push ax
    push bx
    push dx
    push ds
    push es

    push cs
    pop ds

    ; Get original INT 1Ch vector

    mov ax,351Ch
    int 21h

    mov [old_timer],bx
    mov [old_timer+2],es

    ; Install our timer handler

    mov dx,TimerISR
    mov ax,251Ch
    int 21h

mov byte [interrupts_installed],1

    pop es
    pop ds
    pop dx
    pop bx
    pop ax

    ret
RestoreInterrupts:

    push ax
    push dx
    push ds

    push cs
    pop ds

    cmp byte [interrupts_installed],1
    jne RI_Done

    ; Restore original INT 09h handler
    mov dx,[old_keyboard]
    mov ds,[old_keyboard+2]
    mov ax,2509h
    int 21h

    push cs
    pop ds

    ; Restore original INT 1Ch handler
    mov dx,[old_timer]
    mov ds,[old_timer+2]
    mov ax,251Ch
    int 21h

    push cs
    pop ds
    mov byte [interrupts_installed],0

RI_Done:

    pop ds
    pop dx
    pop ax
    ret

ResetClock:

    pushf
    cli
    mov word [game_clock],LEVEL_TIME
    mov word [second_ticks],0
    popf
    ret
TimerISR:

    pushf
    push ax

    ; Always increment raw game ticks for frame pacing
    inc word [cs:game_ticks]

    ; Section 5.10: Freeze clock while paused, dying, or after flag pole touch
    cmp byte [cs:game_paused],0
    jne TI_Blink

    cmp byte [cs:mario_dying],0
    jne TI_Blink

    cmp byte [cs:level_won],0
    jne TI_Blink

    ; Accurate 1-second countdown from 18.206 Hz PIT timer ticks
    add word [cs:second_ticks],1000
    cmp word [cs:second_ticks],18206
    jb TI_Blink

    sub word [cs:second_ticks],18206

    ; Decrement game clock until it reaches 0
    cmp word [cs:game_clock],0
    je TI_Blink

    dec word [cs:game_clock]

TI_Blink:

    ; Update blinking state
    inc byte [cs:blink_divider]

    cmp byte [cs:blink_divider],9
    jb TI_Chain

    mov byte [cs:blink_divider],0

    xor byte [cs:blink_state],1

TI_Chain:

    ; Restore registers and flags
    pop ax
    popf

    ; Continue original BIOS timer handler
    jmp far [cs:old_timer]
DrawEnemies:
    push ax
    push bx
    push si

    xor bx,bx

DE_Loop:
    cmp bx,[enemy_count]
    jae DE_Done

    mov si,bx
    shl si,1
    mov ax,[enemy_x+si]

    call EntityScreenX
    jc DE_Next

    mov dx,[enemy_y+si]

    cmp byte [enemy_type+bx],0
    je DE_Goomba

    push word SPRITE_NORMAL
    push word Koopa_Walk
    push dx
    push ax
    call DrawSprite
    jmp DE_Next

DE_Goomba:
    push word SPRITE_NORMAL
    push word Goomba_Walk
    push dx
    push ax
    call DrawSprite

DE_Next:
    inc bx
    jmp DE_Loop

DE_Done:
    pop si
    pop bx
    pop ax
    ret
; Input: AL = tile code. Output: CF = 1 if solid (1..10), CF = 0 if passable (0, 11, 12+)
IsSolidTile:
    cmp al,1
    jb IST_Passable
    cmp al,10
    ja IST_Passable
    stc
    ret
IST_Passable:
    clc
    ret

; Input: AX = points to add to 32-bit score
AddScore:
    mov [last_award],ax          ; <<< NEW
    add [score_low],ax
    adc word [score_high],0
    ret
  

; Input: AX = pixel X, DX = pixel Y of block hit from below
HitBlockFromBelow:
    push ax
    push bx
    push cx
    push dx
    push si

    cmp ax,960
jl No1HBFB_Done
    jmp HBFB_Done
No1HBFB_Done:
    cmp dx,192
jl No2HBFB_Done
    jmp HBFB_Done
No2HBFB_Done:
    shr ax,4
    mov cx,ax           ; cx = col
    shr dx,4            ; dx = row

push dx
    mov ax,dx
    mov bx,LEVEL_WIDTH
    mul bx
pop dx
    add ax,cx
    mov si,ax           ; si = working_map index

    mov al,[working_map+si]

    cmp al,TILE_BRICK
    je HBFB_Brick

    cmp al,TILE_QUESTION_COIN
    je HBFB_CoinBlock

    cmp al,TILE_QUESTION_MUSH
    je HBFB_MushBlock

    jmp HBFB_Done

HBFB_Brick:
    cmp byte [hero_hp],SUPER_HP
   je HBFB_BrickBreak           ; changed
    jmp HBFB_Done                ; changed (jmp has no distance limit)
HBFB_BrickBreak:                 ; new label
    mov byte [working_map+si],TILE_SKY
    mov ax,50
    call AddScore
    mov bx,cx                    ; <<< NEW
    shl bx,4                     ; <<< NEW
    shl dx,4                     ; <<< NEW
    sub dx,8                     ; <<< NEW
    call SpawnPopup              ; <<< NEW
    jmp HBFB_Done

HBFB_MushBlock:
    mov byte [working_map+si],TILE_EMPTY
    mov byte [mushroom_active],1
    mov byte [mushroom_rise],8          ; NEW: 8 frames x 2px = 16px rise
    shl cx,4
    mov [mushroom_x],cx
    shl dx,4                            ; CHANGED: no "dec dx" any more,
    mov [mushroom_y],dx                 ; it starts inside the block
    mov word [mushroom_vx],2
    mov word [mushroom_vy],0
    mov ax,[hero_x]                     ; run AWAY from Mario
    cmp ax,[mushroom_x]
    jbe HBFB_MushGo
    mov word [mushroom_vx],-2
HBFB_MushGo:
    jmp HBFB_Done

HBFB_CoinBlock:
    mov byte [working_map+si],TILE_EMPTY
    inc word [coins]
    mov ax,200
    call AddScore

    ; Spawn pop-up coin above the block
    mov byte [popup_coin_active],1
    shl cx,4
    mov [popup_coin_x],cx
    dec dx
    shl dx,4
    mov [popup_coin_y],dx
    mov byte [popup_coin_timer],8   ; Visible for 30 frames
    mov ax,200                   ; <<< NEW
    mov bx,cx                    ; <<< NEW
    sub dx,16                    ; <<< NEW
    call SpawnPopup              ; <<< NEW
    jmp HBFB_Done

HBFB_Done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; Input: AX = pixel X, DX = pixel Y (checks Coin & Flag overlap)
CheckLiquidAtPoint:
    push ax
    push bx
    push cx
    push dx
    push si

    cmp ax,960
    jae CLAP_Done
    cmp dx,192
    jae CLAP_Done

    mov cx,ax
    shr cx,4            ; col
    mov bx,dx
    shr bx,4            ; row

    mov ax,bx
    mov dx,LEVEL_WIDTH
    mul dx
    add ax,cx
    mov si,ax

    mov al,[working_map+si]

    cmp al,TILE_COIN
    je CLAP_Coin

    cmp al,TILE_FLAG
    je CLAP_Flag

    cmp al,13           ; TILE_FLAG_ROD if defined
    je CLAP_Flag

    jmp CLAP_Done

CLAP_Coin:
    mov byte [working_map+si],TILE_SKY
    inc word [coins]
    mov ax,200
    call AddScore
     shl cx,4                     ; <<< NEW
    mov dx,bx                    ; <<< NEW
    shl dx,4                     ; <<< NEW
    sub dx,8                     ; <<< NEW
    mov bx,cx                    ; <<< NEW
    call SpawnPopup              ; <<< NEW
    jmp CLAP_Done

CLAP_Flag:
    cmp byte [level_won],1
    je CLAP_Done
    mov byte [level_won],1
    mov byte [game_status],1
    mov ax,160
    sub ax,[hero_y]
    jnc CLAP_FlagPos
    xor ax,ax
CLAP_FlagPos:
    mov bx,10
    mul bx
    call AddScore

CLAP_Done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; Checks Mario's center/head/feet for Coins and Flag Pole
CheckLiquidInteractions:
    push ax
    push dx

    mov ax,[hero_x]
    add ax,4
    mov dx,[hero_y]
    add dx,8
    call CheckLiquidAtPoint

    mov ax,[hero_x]
    add ax,11
    mov dx,[hero_y]
    add dx,8
    call CheckLiquidAtPoint

    cmp byte [hero_hp],SUPER_HP
    jne CLI_Done

    mov ax,[hero_x]
    add ax,8
    mov dx,[hero_y]
    sub dx,8
    call CheckLiquidAtPoint

CLI_Done:
    pop dx
    pop ax
    ret

; Horizontal movement with solid wall collision (Left/Right)
MoveHeroX:
    push ax
    push bx
    push cx
    push dx

    cmp byte [key_state+KEY_LEFT],1
    jne MHX_CheckRight

    mov byte [hero_direction],1
    xor byte [hero_anim_frame],1

    mov ax,[hero_x]
    sub ax,HERO_SPEED
    jnc MHX_LeftBoundsOK
    xor ax,ax
MHX_LeftBoundsOK:
    mov bx,ax           ; bx = candidate hero_x (left edge)

    ; Check bottom-left (bx, hero_y + 15)
    mov dx,[hero_y]
    add dx,15
    push dx
    push bx
    call GetTile
    call IsSolidTile
    jc MHX_HitLeft

    ; Check mid-left (bx, hero_y)
    mov dx,[hero_y]
    push dx
    push bx
    call GetTile
    call IsSolidTile
    jc MHX_HitLeft

    ; Check top-left if Super Mario (bx, hero_y - 16)
    cmp byte [hero_hp],SUPER_HP
je MHX_No
    jmp MHX_ApplyX
MHX_No:
    mov dx,[hero_y]
    sub dx,16
    push dx
    push bx
    call GetTile
    call IsSolidTile
    jc MHX_HitLeft

    jmp MHX_ApplyX

MHX_HitLeft:
    and bx,0FFF0h
    add bx,16
    jmp MHX_ApplyX

MHX_CheckRight:
    cmp byte [key_state+KEY_RIGHT],1
    jne MHX_Idle

    mov byte [hero_direction],0
    xor byte [hero_anim_frame],1

    mov bx,[hero_x]
    add bx,HERO_SPEED
    cmp bx,MAX_HERO_X
    jbe MHX_RightBoundsOK
    mov bx,MAX_HERO_X
MHX_RightBoundsOK:
    mov cx,bx
    add cx,15           ; cx = right edge

    ; Check bottom-right (cx, hero_y + 15)
    mov dx,[hero_y]
    add dx,15
    push dx
    push cx
    call GetTile
    call IsSolidTile
    jc MHX_HitRight

    ; Check mid-right (cx, hero_y)
    mov dx,[hero_y]
    push dx
    push cx
    call GetTile
    call IsSolidTile
    jc MHX_HitRight

    ; Check top-right if Super Mario (cx, hero_y - 16)
    cmp byte [hero_hp],SUPER_HP
    jne MHX_ApplyX
    mov dx,[hero_y]
    sub dx,16
    push dx
    push cx
    call GetTile
    call IsSolidTile
    jc MHX_HitRight

    jmp MHX_ApplyX

MHX_HitRight:
    and cx,0FFF0h
    sub cx,16
    mov bx,cx

MHX_ApplyX:
    mov [hero_x],bx
    jmp MHX_Done

MHX_Idle:
    mov byte [hero_anim_frame],0

MHX_Done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; Vertical movement: Jump trigger, Gravity, Head-Bonk, Landing & Pit Reset
MoveHeroY:
    push ax
    push bx
    push cx
    push dx

    ; Trigger jump if on ground and UP or SPACE pressed
    cmp byte [hero_on_ground],1
    jne MHY_ApplyGravity

    cmp byte [key_state+KEY_UP],1
    je MHY_StartJump
    cmp byte [key_state+KEY_SPACE],1
    jne MHY_ApplyGravity

MHY_StartJump:
    mov word [hero_velocity_y],-15
    mov byte [hero_on_ground],0

MHY_ApplyGravity:
    mov ax,[hero_velocity_y]
    add [hero_y],ax

    ; Prevent Mario from going above the playable screen
    cmp byte [hero_hp],SUPER_HP
    jne MHY_SmallLimit

    cmp word [hero_y],32
    jge MHY_Continue
    mov word [hero_y],32
    mov word [hero_velocity_y],0
    jmp MHY_Continue

MHY_SmallLimit:
    cmp word [hero_y],16
    jge MHY_Continue
    mov word [hero_y],16
    mov word [hero_velocity_y],0

MHY_Continue:
    cmp word [hero_velocity_y],10

    jge MHY_CheckVertical
    add word [hero_velocity_y],2

MHY_CheckVertical:
    cmp word [hero_velocity_y],0
    jge MHY_Falling

    ; --- Moving Upward: Check Head Collision ---
    mov dx,[hero_y]
    cmp byte [hero_hp],SUPER_HP
    jne MHY_HeadYReady
    sub dx,16
MHY_HeadYReady:
    mov cx,dx           ; cx = head_y

    mov ax,[hero_x]
    add ax,2
    push cx
    push ax
    call GetTile
    call IsSolidTile
    jnc MHY_CheckHeadRight

    mov ax,[hero_x]
    add ax,2
    mov dx,cx
    call HitBlockFromBelow
    jmp MHY_SnapHead

MHY_CheckHeadRight:
    mov ax,[hero_x]
    add ax,13
    push cx
    push ax
    call GetTile
    call IsSolidTile
jc IsSolidNo
    jmp MHY_Done
IsSolidNo:
    mov ax,[hero_x]
    add ax,13
    mov dx,cx
    call HitBlockFromBelow

MHY_SnapHead:
    and cx,0FFF0h
    add cx,16
    cmp byte [hero_hp],SUPER_HP
    jne MHY_StoreHeadY
    add cx,16
MHY_StoreHeadY:
    mov [hero_y],cx
    mov word [hero_velocity_y],0
    jmp MHY_Done

    ; --- Falling / Ground Check ---
MHY_Falling:
    mov cx,[hero_y]
    add cx,16           ; cx = foot_y

    mov ax,[hero_x]
    add ax,2
    push cx
    push ax
    call GetTile
    call IsSolidTile
    jc MHY_Landed

    mov ax,[hero_x]
    add ax,13
    push cx
    push ax
    call GetTile
    call IsSolidTile
    jc MHY_Landed

    mov byte [hero_on_ground],0

    ; Pit fall check
    cmp word [hero_y],176
    jb MHY_Done
    mov byte [hero_hp],SMALL_HP
    mov word [hero_y],144
    mov word [hero_velocity_y],0
    mov byte [hero_on_ground],1
    call ResetCamera
    jmp MHY_Done

MHY_Landed:
    and cx,0FFF0h
    sub cx,16
    mov [hero_y],cx
    mov word [hero_velocity_y],0
    mov byte [hero_on_ground],1

MHY_Done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; Moves Mushroom, applies gravity, and transforms Mario into Super Mario on touch


UpdateMushroom:
    push ax
    push bx
    push cx
    push dx

    cmp byte [mushroom_active],1
    je UM_Active
    jmp UM_Done

UM_Active:
    cmp byte [mushroom_rise],0
    je UM_Walk
    sub word [mushroom_y],2
    dec byte [mushroom_rise]
    jmp UM_Done

UM_Walk:
    ; Horizontal movement
    mov ax,[mushroom_x]
    add ax,[mushroom_vx]
    cmp ax,0
    jl UM_ReverseX
    cmp ax,MAX_HERO_X
    ja UM_ReverseX

    mov bx,ax
    cmp word [mushroom_vx],0
    jl UM_CheckLeft
    add bx,15

UM_CheckLeft:
    mov dx,[mushroom_y]
    add dx,8

    push ax
    push dx
    push bx
    call GetTile
    call IsSolidTile
    pop ax
    jc UM_ReverseX

    mov [mushroom_x],ax
    jmp UM_Gravity

UM_ReverseX:
    neg word [mushroom_vx]

UM_Gravity:
    mov ax,[mushroom_vy]
    add [mushroom_y],ax
    cmp word [mushroom_vy],8
    jge UM_CheckFloor
    inc word [mushroom_vy]

UM_CheckFloor:
    mov cx,[mushroom_y]
    add cx,16
    mov ax,[mushroom_x]
    add ax,8
    push cx
    push ax
    call GetTile
    call IsSolidTile
    jnc UM_CheckPit

    and cx,0FFF0h
    sub cx,16
    mov [mushroom_y],cx
    mov word [mushroom_vy],0
    jmp UM_CheckCollect

UM_CheckPit:
    cmp word [mushroom_y],176
    jb UM_CheckCollect
    mov byte [mushroom_active],0
    jmp UM_Done

UM_CheckCollect:
    ; Check horizontal overlap from both sides
    mov ax,[hero_x]
    add ax,15
    cmp ax,[mushroom_x]
    jl UM_Done

    mov ax,[mushroom_x]
    add ax,15
    cmp ax,[hero_x]
    jl UM_Done

    ; Check vertical overlap
    mov ax,[hero_y]
    add ax,15
    cmp ax,[mushroom_y]
    jl UM_Done

    mov bx,[hero_y]
    cmp byte [hero_hp],SUPER_HP
    jne UM_TopReady
    sub bx,16

UM_TopReady:
    mov ax,[mushroom_y]
    add ax,15
    cmp ax,bx
    jl UM_Done

    ; Collected! Grow into Super Mario
    mov byte [mushroom_active],0
    mov byte [hero_hp],SUPER_HP

call AddLife 

    mov ax,1000
    call AddScore

    mov bx,[mushroom_x]
    mov dx,[mushroom_y]
    sub dx,8
    call SpawnPopup

UM_Done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

DrawMushroom:
    push ax
    cmp byte [mushroom_active],1
    jne DMush_Done
    mov ax,[mushroom_x]
    call EntityScreenX
    jc DMush_Done
    push word SPRITE_NORMAL
    push word Mushroom
    push word [mushroom_y]
    push ax
    call DrawSprite
DMush_Done:
    pop ax
    ret

UpdatePopupCoin:
    cmp byte [popup_coin_active],1
    jne UPC_Done

    sub word [popup_coin_y],2         ; Float upward 2 pixels per frame
    dec byte [popup_coin_timer]
    jnz UPC_Done

    mov byte [popup_coin_active],0    ; Disappear when timer hits 0

UPC_Done:
    ret

DrawPopupCoin:
    push ax
    cmp byte [popup_coin_active],1
    jne DPC_Done

    mov ax,[popup_coin_x]
    call EntityScreenX
    jc DPC_Done

    push word SPRITE_NORMAL
    push word Coin
    push word [popup_coin_y]
    push ax
    call DrawSprite

DPC_Done:
    pop ax
    ret
;==============================================
; my part 
;===========================================
; =====================================================================
;  MISSING MODULES  -  Super Mario Engine (EL2003)
;
;  HOW TO USE (nothing of your code is changed, only added):
;
;  STEP 1  Paste EVERYTHING below (from "BEGIN INSERT" to "END INSERT")
;          into mario.asm, right AFTER the "ret" of DrawMushroom and
;          BEFORE the banner  "; PROGRAM START".
;
;  STEP 2  In  start:  add ONE new line right after  "call InstallTimer"
;          (before the "; MAIN GAME LOOP" banner):
;
;              jmp GameStates
;
;          Your old MainLoop stays in the file untouched (it simply is
;          not used any more); the new state machine calls your own
;          procedures: MoveHeroX, MoveHeroY, CheckLiquidInteractions,
;          UpdateMushroom, UpdateCamera, DrawMap, DrawMushroom,
;          DrawEnemies, PresentFrame, ClearBuffer, ...
;
;  Modules covered here:
;    M10 (entity collision), M11 (enemies / shells), M13 (HUD, score,
;    decimal conversion, text), M14 (state machine + all screens),
;    M15 (death, win, ResetLevel, NewGame, restart, exit).
; =====================================================================

; ============================ BEGIN INSERT ============================

; =====================================================
; NEW CONSTANTS
; =====================================================

; Game states (jump-table index)
ST_TITLE        equ 0
ST_PLAYING      equ 1
ST_PAUSED       equ 2
ST_DYING        equ 3
ST_LIFELOST     equ 4
ST_WIN          equ 5
ST_LEVELDONE    equ 6
ST_GAMEOVER     equ 7
ST_EXIT         equ 8

; Enemy states
EN_WALK         equ 0
EN_FLAT         equ 1          ; stomped Goomba
EN_SHELL        equ 2          ; stationary shell
EN_SLIDE        equ 3          ; sliding shell
EN_GONE         equ 4
EN_WAIT         equ 5          ; not activated yet

ENEMY_HIDE      equ 0F000h     ; x value that is never on screen
INVULN_TICKS    equ 36         ; about 2 seconds at 18 ticks/second

; =====================================================
; NEW VARIABLES
; =====================================================

game_state:     db 0
menu_sel:       db 0
need_die:       db 0
death_pit:      db 0
hero_hidden:    db 0
win_phase:      db 0
stomp_chain:    db 0
bounce_pend:    db 0               ; <<< NEW
bounce_y:       dw 0               ; <<< NEW
bounce_vy:      dw 0               ; <<< NEW

invuln_timer:   dw 0
state_timer:    dw 0
death_vy:       dw 0
prev_hero_x:    dw 32
prev_camera:    dw 0
bonus_pts:      dw 0
final_time:     dw 0

font_off:       dw 0
font_seg:       dw 0

; Enemy runtime records (authoritative positions / states).
; enemy_x / enemy_y of your original data are only used for drawing;
; SyncEnemies copies the live values into them each frame.
enemy_start_x:  dw 208,222,720,880,500,768
en_x:           dw 160,272,416,704,496,768
en_y:           dw 144,144,144,144,144,144
en_timer:       dw 0,0,0,0,0,0
en_state:       times 6 db EN_WAIT
en_dir:         db -1,-1,-1,-1,-1,-1
en_grace:       times 6 db 0

; Stomp chain table (Section 5.4)
stomp_points:   dw 100,200,400,500,800,1000,2000,4000,5000,8000

; Strings (zero terminated)
str_score:      db 'SCORE',0
str_coins:      db 'COINS',0
str_world:      db 'WORLD',0
str_world_v:    db '1-1',0
str_time:       db 'TIME',0
str_lives:      db 'LIVES',0
str_title:      db 'SUPER MARIO ENGINE',0
str_start:      db 'START GAME',0
str_exit:       db 'EXIT',0
str_keys:       db 'UP/DOWN + ENTER',0
str_team1:      db 'EL2003 COAL SEMESTER PROJECT',0
str_team2:      db 'TEAM:Bushra and Midhat',0
str_paused:     db 'PAUSED',0
str_gameover:   db 'GAME OVER',0
str_final:      db 'FINAL SCORE',0
str_press:      db 'PRESS ENTER',0
str_complete:   db 'LEVEL COMPLETE',0
str_timeleft:   db 'TIME LEFT',0
str_bonus:      db 'TIME BONUS',0

; Jump table for the state machine (Section 5.12)
StateTable:
    dw ST_TitleFrame
    dw ST_PlayFrame
    dw ST_PausedFrame
    dw ST_DyingFrame
    dw ST_LifeLostFrame
    dw ST_WinFrame
    dw ST_LevelDoneFrame
    dw ST_GameOverFrame
    dw ST_ExitFrame

; =====================================================
; MODULE 13: FONT SETUP (BIOS 8x8 ROM font, INT 10h)
; =====================================================
InitFont:
    push ax
    push bx
    push cx
    push dx
    push bp
    push es
    mov ax,1130h
    mov bh,03h              ; 8x8 font, characters 0..127
    int 10h
    mov [font_off],bp
    mov [font_seg],es
    pop es
    pop bp
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =====================================================
; MODULE 13: DRAWCHAR
;   [BP+4]=x  [BP+6]=y  [BP+8]=ASCII char  [BP+10]=colour
; Draws one 8x8 character into the frame buffer.
; =====================================================
DrawChar:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push ds
    push es

    cmp word [bp+4],312
    ja DC_Done
    cmp word [bp+6],192
    ja DC_Done

    mov dx,[bp+10]          ; DL = colour
    mov di,[bp+6]
    mov bx,di
    shl di,8
    shl bx,6
    add di,bx
    add di,[bp+4]           ; DI = y*320 + x

    mov ax,[frame_buffer_segment]
    mov es,ax

    mov ax,[bp+8]
    and ax,7Fh
    shl ax,3
    add ax,[font_off]
    mov si,ax
    mov ax,[font_seg]
    mov ds,ax               ; DS:SI = glyph bitmap

    cld
    mov ch,8
DC_Row:
    lodsb
    mov cl,8
DC_Col:
    shl al,1
    jnc DC_Skip
    mov [es:di],dl
DC_Skip:
    inc di
    dec cl
    jnz DC_Col
    add di,312
    dec ch
    jnz DC_Row

DC_Done:
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 8

; =====================================================
; MODULE 13: DRAWTEXT
;   [BP+4]=x  [BP+6]=y  [BP+8]=string address  [BP+10]=colour
; =====================================================
DrawText:
    push bp
    mov bp,sp
    push ax
    push bx
    push si

    mov si,[bp+8]
    mov bx,[bp+4]
TX_Loop:
    mov al,[si]
    or al,al
    jz TX_Done
    xor ah,ah
    push word [bp+10]
    push ax
    push word [bp+6]
    push bx
    call DrawChar
    add bx,8
    inc si
    jmp TX_Loop
TX_Done:
    pop si
    pop bx
    pop ax
    pop bp
    ret 8

; =====================================================
; MODULE 13: DRAWNUMBER  (decimal conversion, zero padded)
;   [BP+4]=x [BP+6]=y [BP+8]=value [BP+10]=digits(1..5) [BP+12]=colour
; Repeated division by 10, remainders pushed, popped in reverse.
; =====================================================
DrawNumber:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx

    mov ax,[bp+8]
    mov cx,[bp+10]
    mov bx,10
DN_Div:
    xor dx,dx
    div bx
    add dl,'0'
    push dx
    loop DN_Div

    mov cx,[bp+10]
    mov bx,[bp+4]
DN_Print:
    pop ax
    push word [bp+12]
    push ax
    push word [bp+6]
    push bx
    call DrawChar
    add bx,8
    loop DN_Print

    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 10

; =====================================================
; MODULE 13: DRAWSCORE (32-bit score, 6 digits)
;   [BP+4]=x [BP+6]=y [BP+8]=colour
; 32-bit divide by 10 done with two DIVs.
; =====================================================
DrawScore:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov si,[score_high]
    mov di,[score_low]
    mov bx,10
    mov cx,6
DSC_Div:
    mov ax,si
    xor dx,dx
    div bx                  ; high word / 10
    mov si,ax
    mov ax,di
    div bx                  ; (remainder:low) / 10
    mov di,ax
    add dl,'0'
    push dx
    loop DSC_Div

    mov cx,6
    mov bx,[bp+4]
DSC_Print:
    pop ax
    push word [bp+8]
    push ax
    push word [bp+6]
    push bx
    call DrawChar
    add bx,8
    loop DSC_Print

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 6

; =====================================================
; MODULE 13: CLAMPSCORE  (score never exceeds 999,999 = 0F423Fh)
; =====================================================
ClampScore:
    push ax
    mov ax,[score_high]
    cmp ax,0Fh
    jb CLS_Done
    ja CLS_Set
    cmp word [score_low],423Fh
    jbe CLS_Done
CLS_Set:
    mov word [score_high],0Fh
    mov word [score_low],423Fh
CLS_Done:
    pop ax
    ret

; =====================================================
; MODULE 13: ADDLIFE / CHECKCOINLIFE
; =====================================================
AddLife:
    cmp byte [hero_lives],MAX_LIVES
    jae ADL_Done
    inc byte [hero_lives]
ADL_Done:
    ret

CheckCoinLife:
    cmp word [coins],EXTRA_LIFE_COINS
    jb CCL_Done
    sub word [coins],EXTRA_LIFE_COINS
    call AddLife
CCL_Done:
    ret

; =====================================================
; MODULE 13: DRAWHUD  (top 16-pixel strip, never scrolls)
; =====================================================
DrawHUD:
    push ax
    call ClampScore

    push word COLOR_BLACK
    push word 16
    push word SCREEN_WIDTH
    push word 0
    push word 0
    call FillRect

    ; ---- labels (row y = 0)
    push word COLOR_TEXT
    push word str_score
    push word 0
    push word 8
    call DrawText

    push word COLOR_TEXT
    push word str_coins
    push word 0
    push word 72
    call DrawText

    push word COLOR_TEXT
    push word str_world
    push word 0
    push word 128
    call DrawText

    push word COLOR_TEXT
    push word str_time
    push word 0
    push word 184
    call DrawText

    push word COLOR_TEXT
    push word str_lives
    push word 0
    push word 232
    call DrawText

    ; ---- values (row y = 8)
    push word 14
    push word 8
    push word 8
    call DrawScore

    push word 14
    push word 'x'
    push word 8
    push word 72
    call DrawChar
    push word 14
    push word 2
    push word [coins]
    push word 8
    push word 80
    call DrawNumber

    push word 14
    push word str_world_v
    push word 8
    push word 128
    call DrawText

    push word 14
    push word 3
    push word [game_clock]
    push word 8
    push word 184
    call DrawNumber

    push word 14
    push word 'x'
    push word 8
    push word 232
    call DrawChar
    xor ax,ax
    mov al,[hero_lives]
    push word 14
    push word 2
    push ax
    push word 8
    push word 240
    call DrawNumber

    ; ---- hearts (ROM font character 3)
    push word 12
    push word 3
    push word 4
    push word 286
    call DrawChar

    mov ax,8                        ; empty heart = dark grey
    cmp byte [hero_hp],SUPER_HP
    jne HUD_Empty
    mov ax,12                       ; filled heart = red
HUD_Empty:
    push ax
    push word 3
    push word 4
    push word 300
    call DrawChar

    pop ax
    ret

; =====================================================
; MODULE 10: RECTOVERLAP  (rectangle overlap test)
;   [BP+4]=x1 [BP+6]=y1 [BP+8]=w1 [BP+10]=h1
;   [BP+12]=x2 [BP+14]=y2 [BP+16]=w2 [BP+18]=h2
;   Output: CF = 1 if the rectangles overlap
; =====================================================
RectOverlap:
    push bp
    mov bp,sp
    push ax

    mov ax,[bp+12]
    add ax,[bp+16]
    cmp [bp+4],ax
    jge RO_No

    mov ax,[bp+4]
    add ax,[bp+8]
    cmp [bp+12],ax
    jge RO_No

    mov ax,[bp+14]
    add ax,[bp+18]
    cmp [bp+6],ax
    jge RO_No

    mov ax,[bp+6]
    add ax,[bp+10]
    cmp [bp+14],ax
    jge RO_No

    pop ax
    pop bp
    stc
    ret 16
RO_No:
    pop ax
    pop bp
    clc
    ret 16

; =====================================================
; MODULE 11: SOLIDAT  (tile at pixel is solid?)
;   [BP+4]=pixel x  [BP+6]=pixel y     Output: CF = 1 if solid
; =====================================================
SolidAt:
    push bp
    mov bp,sp
    push ax
    push word [bp+6]
    push word [bp+4]
    call GetTile
    call IsSolidTile
    pop ax
    pop bp
    ret 4

; =====================================================
; MODULE 11: ENEMYBLOCKEDBY
;   [BP+4]=x  [BP+6]=y  [BP+8]=index of the asking enemy
;   Output: CF = 1 if another walking enemy is in the way
; =====================================================
EnemyBlockedBy:
    push bp
    mov bp,sp
    push ax
    push bx
    push si

    xor bx,bx
EBB_Loop:
    cmp bx,[enemy_count]
    jae EBB_No
    cmp bx,[bp+8]
    je EBB_Next
    cmp byte [en_state+bx],EN_WALK
    jne EBB_Next
    mov si,bx
    shl si,1
    mov ax,[en_x+si]
    sub ax,[bp+4]
    jge EBB_AbsX
    neg ax
EBB_AbsX:
    cmp ax,12
    jae EBB_Next
    mov ax,[en_y+si]
    sub ax,[bp+6]
    jge EBB_AbsY
    neg ax
EBB_AbsY:
    cmp ax,8
    jae EBB_Next
    stc
    jmp EBB_Exit
EBB_Next:
    inc bx
    jmp EBB_Loop
EBB_No:
    clc
EBB_Exit:
    pop si
    pop bx
    pop ax
    pop bp
    ret 6

; =====================================================
; MODULE 11: ENEMYGRAVITY  [BP+4] = enemy index
; Falls 4 px/frame until a solid tile is under the centre.
; Falling below the map removes the enemy.
; =====================================================
EnemyGravity:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push si
    push di

    mov bx,[bp+4]
    mov si,bx
    shl si,1
    mov cx,[en_x+si]
    add cx,8
    mov di,[en_y+si]
    add di,16
    push di
    push cx
    call SolidAt
    jc EG_Ground
    add word [en_y+si],4
    cmp word [en_y+si],200
    jb EG_Done
    mov byte [en_state+bx],EN_GONE
    jmp EG_Done
EG_Ground:
    and di,0FFF0h
    sub di,16
    mov [en_y+si],di
EG_Done:
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

; =====================================================
; MODULE 11: ENEMYWALK  [BP+4] = enemy index
; Goomba: 0.5 px/frame (every second tick), walks off ledges.
; Koopa : 1 px/frame, turns at platform edges.
; Both turn at walls and at other enemies.
; =====================================================
EnemyWalk:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov bx,[bp+4]
    mov si,bx
    shl si,1

    cmp byte [enemy_type+bx],0
    jne EW_Move
    test word [game_ticks],1
    jnz EW_Fall
EW_Move:
    mov al,[en_dir+bx]
    cbw
    mov cx,[en_x+si]
    add cx,ax                       ; CX = candidate x
    mov dx,cx
    test ax,ax
    js EW_Probe
    add dx,15                       ; DX = leading edge
EW_Probe:
    mov di,[en_y+si]
    add di,8
    push di
    push dx
    call SolidAt                    ; wall in front?
    jc EW_Turn

    mov di,[en_y+si]
    push bx
    push di
    push cx
    call EnemyBlockedBy             ; another enemy in front?
    jc EW_Turn

  
    mov di,[en_y+si]
    add di,16
    push di
    push dx
    call SolidAt                    ; Koopa: ground under front foot?
    jnc EW_Turn
EW_Apply:
    mov [en_x+si],cx
    jmp EW_Fall
EW_Turn:
    neg byte [en_dir+bx]
EW_Fall:
    push bx
    call EnemyGravity

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

; =====================================================
; MODULE 11: ENEMYFLAT  [BP+4] = index (flattened Goomba timer)
; =====================================================
EnemyFlat:
    push bp
    mov bp,sp
    push bx
    push si
    mov bx,[bp+4]
    mov si,bx
    shl si,1
    dec word [en_timer+si]
    jnz EF_Done
    mov byte [en_state+bx],EN_GONE
EF_Done:
    pop si
    pop bx
    pop bp
    ret 2

; =====================================================
; MODULE 11: ENEMYSHELLIDLE  [BP+4] = index (stationary shell)
; =====================================================
EnemyShellIdle:
    push bp
    mov bp,sp
    push bx
    mov bx,[bp+4]
    cmp byte [en_grace+bx],0
    je ESI_NoGrace
    dec byte [en_grace+bx]
ESI_NoGrace:
    push bx
    call EnemyGravity
    pop bx
    pop bp
    ret 2

; =====================================================
; MODULE 11: SHELLKILLOTHERS  [BP+4] = index of sliding shell
; Every walking enemy touched by the shell is removed (+500).
; =====================================================
ShellKillOthers:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov di,[bp+4]
    mov si,di
    shl si,1
    mov ax,[en_x+si]                ; shell x
    mov dx,[en_y+si]                ; shell y
    xor bx,bx
SK_Loop:
    cmp bx,[enemy_count]
    jb SK_Body
    jmp SK_Done
SK_Body:
    cmp bx,di
    je SK_Next
    cmp byte [en_state+bx],EN_WALK
    jne SK_Next
    mov si,bx
    shl si,1
    mov cx,[en_x+si]
    sub cx,ax
    jge SK_AbsX
    neg cx
SK_AbsX:
    cmp cx,14
    jae SK_Next
    mov cx,[en_y+si]
    sub cx,dx
    jge SK_AbsY
    neg cx
SK_AbsY:
    cmp cx,12
    jae SK_Next
    mov byte [en_state+bx],EN_GONE
    push ax
    mov ax,500
    call AddScore
     push bx                      ; <<< NEW
    call AwardAtEnemy            ; <<< NEW
    pop ax
SK_Next:
    inc bx
    jmp SK_Loop
SK_Done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

; =====================================================
; MODULE 11: ENEMYSLIDE  [BP+4] = index (sliding shell, 4 px/frame)
; =====================================================
EnemySlide:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov bx,[bp+4]
    mov si,bx
    shl si,1

    cmp byte [en_grace+bx],0
    je ESL_NoGrace
    dec byte [en_grace+bx]
ESL_NoGrace:
    mov al,[en_dir+bx]
    cbw
    shl ax,2                        ; +4 or -4
    mov cx,[en_x+si]
    add cx,ax
    mov dx,cx
    test ax,ax
    js ESL_Probe
    add dx,15
ESL_Probe:
    mov di,[en_y+si]
    add di,8
    push di
    push dx
    call SolidAt
    jnc ESL_Apply
    neg byte [en_dir+bx]            ; bounce off the wall
    jmp ESL_Kill
ESL_Apply:
    mov [en_x+si],cx
ESL_Kill:
    push bx
    call ShellKillOthers
    push bx
    call EnemyGravity

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

; =====================================================
; MODULE 11: ENEMYSTEP  [BP+4] = index
; Activation, removal far to the left, and state dispatch.
; =====================================================
EnemyStep:
    push bp
    mov bp,sp
    push ax
    push bx
    push si

    mov bx,[bp+4]
    mov si,bx
    shl si,1

    mov al,[en_state+bx]
    cmp al,EN_GONE
    jne ES_Live
    jmp ES_Done
ES_Live:
    cmp al,EN_WAIT
    jne ES_NotWait
    mov ax,[en_x+si]                ; wake up within one tile of the screen
    sub ax,[camera_x]
    cmp ax,336
    jge ES_Done
    mov byte [en_state+bx],EN_WALK
    jmp ES_Done
ES_NotWait:
    mov ax,[en_x+si]                ; far left of the camera -> removed
    sub ax,[camera_x]
    cmp ax,-32
    jge ES_Alive
    mov byte [en_state+bx],EN_GONE
    jmp ES_Done
ES_Alive:
    mov al,[en_state+bx]
    cmp al,EN_WALK
    jne ES_N1
    push bx
    call EnemyWalk
    jmp ES_Done
ES_N1:
    cmp al,EN_FLAT
    jne ES_N2
    push bx
    call EnemyFlat
    jmp ES_Done
ES_N2:
    cmp al,EN_SHELL
    jne ES_N3
    push bx
    call EnemyShellIdle
    jmp ES_Done
ES_N3:
    cmp al,EN_SLIDE
    jne ES_Done
    push bx
    call EnemySlide
ES_Done:
    pop si
    pop bx
    pop ax
    pop bp
    ret 2

; =====================================================
; MODULE 11: UPDATEENEMIES  (walks the whole table)
; =====================================================
UpdateEnemies:
    push bx
    xor bx,bx
UE_Loop:
    cmp bx,[enemy_count]
    jae UE_Done
    push bx
    call EnemyStep
    inc bx
    jmp UE_Loop
UE_Done:
    pop bx
    ret

; =====================================================
; MODULE 11: RESETENEMIES  (back to start positions)
; =====================================================
ResetEnemies:
    push ax
    push bx
    push si
    xor bx,bx
RE_Loop:
    cmp bx,[enemy_count]
    jae RE_Done
    mov si,bx
    shl si,1
    mov ax,[enemy_start_x+si]
    mov [en_x+si],ax
    mov [enemy_x+si],ax
    mov word [en_y+si],144
    mov word [enemy_y+si],144
    mov word [en_timer+si],0
    mov byte [en_state+bx],EN_WAIT
    mov byte [en_dir+bx],0FFh
    mov byte [en_grace+bx],0
    inc bx
    jmp RE_Loop
RE_Done:
    pop si
    pop bx
    pop ax
    ret

; =====================================================
; MODULE 11: SYNCENEMIES
; Copies live positions of walking enemies into your enemy_x/enemy_y
; (used by your DrawEnemies); every other state is hidden there and
; drawn by DrawEnemyExtras (flat Goomba, shells).
; =====================================================
SyncEnemies:
    push ax
    push bx
    push si
    xor bx,bx
SY_Loop:
    cmp bx,[enemy_count]
    jae SY_Done
    mov si,bx
    shl si,1
    mov al,[en_state+bx]
    cmp al,EN_WAIT
    je SY_Publish
    cmp al,EN_WALK
    je SY_Publish
    mov word [enemy_x+si],ENEMY_HIDE
    jmp SY_Next
SY_Publish:
    mov ax,[en_x+si]
    mov [enemy_x+si],ax
    mov ax,[en_y+si]
    mov [enemy_y+si],ax
SY_Next:
    inc bx
    jmp SY_Loop
SY_Done:
    pop si
    pop bx
    pop ax
    ret

; =====================================================
; MODULE 11: DRAWENEMYEXTRAS  (flat Goomba and shells)
; =====================================================
DrawEnemyExtras:
    push ax
    push bx
    push dx
    push si
    xor bx,bx
DX_Loop:
    cmp bx,[enemy_count]
    jae DX_Done
    mov al,[en_state+bx]
    cmp al,EN_FLAT
    je DX_Flat
    cmp al,EN_SHELL
    je DX_Shell
    cmp al,EN_SLIDE
    je DX_Shell
    jmp DX_Next
DX_Flat:
    mov dx,Goomba_Flat
    jmp DX_Draw
DX_Shell:
    mov dx,Shell
DX_Draw:
    mov si,bx
    shl si,1
    mov ax,[en_x+si]
    call EntityScreenX
    jc DX_Next
    push word SPRITE_NORMAL
    push dx
    push word [en_y+si]
    push ax
    call DrawSprite
DX_Next:
    inc bx
    jmp DX_Loop
DX_Done:
    pop si
    pop dx
    pop bx
    pop ax
    ret

; =====================================================
; MODULE 10/11: SCORING HELPERS FOR STOMPS AND KICKS
; =====================================================

; Stomp chain points (Section 5.4); 11th stomp = 1-UP
StompScore:
    push ax
    push bx
    xor bx,bx
    mov bl,[stomp_chain]
    cmp bl,10
    jae STS_OneUp
    shl bx,1
    mov ax,[stomp_points+bx]
    call AddScore
    jmp STS_Inc
STS_OneUp:
    call AddLife
STS_Inc:
    cmp byte [stomp_chain],11
    jae STS_Done
    inc byte [stomp_chain]
STS_Done:
    pop bx
    pop ax
    ret

; KickShell [BP+4] = index : +400, shell slides away from Mario
KickShell:
    push bp
    mov bp,sp
    push ax
    push bx
    push si
    mov bx,[bp+4]
    mov si,bx
    shl si,1
    mov byte [en_state+bx],EN_SLIDE
    mov byte [en_grace+bx],SHELL_GRACE_TIME
    mov byte [en_dir+bx],1
    mov ax,[hero_x]
    cmp ax,[en_x+si]
    jb KS_Go
    mov byte [en_dir+bx],0FFh
KS_Go:
    mov ax,400
    call AddScore
      push bx                      ; <<< NEW
    call AwardAtEnemy            ; <<< NEW
    pop si
    pop bx
    pop ax
    pop bp
    ret 2

; HurtHero : Super -> Small (2 s invulnerable), Small -> dies
HurtHero:
    cmp byte [hero_hp],SUPER_HP
    jne HH_Die
    mov byte [hero_hp],SMALL_HP
    mov word [invuln_timer],INVULN_TICKS
    ret
HH_Die:
    mov byte [need_die],1
    ret

; HeroStompEnemy [BP+4] = index : defeat / flatten / stop shell + bounce
HeroStompEnemy:
    push bp
    mov bp,sp
    push ax
    push bx
    push si

    mov bx,[bp+4]
    mov si,bx
    shl si,1
    mov al,[en_state+bx]
    cmp al,EN_SHELL
    jne HS_NotIdle
    push bx
    call KickShell
    jmp HS_Bounce
HS_NotIdle:
    cmp al,EN_SLIDE
    jne HS_Walker
    mov byte [en_state+bx],EN_SHELL
    mov byte [en_grace+bx],SHELL_GRACE_TIME
    jmp HS_Points
HS_Walker:
    cmp byte [enemy_type+bx],0
    jne HS_Koopa
    mov byte [en_state+bx],EN_FLAT
    mov word [en_timer+si],GOOMBA_FLAT_TIME
    jmp HS_Points
HS_Koopa:
    mov byte [en_state+bx],EN_SHELL
    mov byte [en_grace+bx],SHELL_GRACE_TIME
HS_Points:
    mov word [last_award],0      ; <<< NEW
    call StompScore
    push bx                      ; <<< NEW
    call AwardAtEnemy            ; <<< NEW
HS_Bounce:
    mov ax,[en_y+si]
    sub ax,16
    mov [bounce_y],ax               ; CHANGED: stored, applied later
    mov word [bounce_vy],-10
    cmp byte [key_state+KEY_SPACE],1
    jne HS_Set
    mov word [bounce_vy],-15
HS_Set:
    mov byte [bounce_pend],1        ; CHANGED
    pop si
    pop bx
    pop ax
    pop bp
    ret 2

; HeroEnemyContact [BP+4] = index : decides stomp / kick / hurt (Sec 5.6)

HeroEnemyContact:
    push bp
    mov bp,sp
    push ax
    push bx
    push si

    mov bx,[bp+4]
    mov si,bx
    shl si,1

    cmp byte [en_grace+bx],0
    je HC_Check
    jmp HC_Done

HC_Check:
    cmp word [hero_velocity_y],0
    jle HC_NotStomp

    mov ax,[hero_y]
    add ax,16
    sub ax,[en_y+si]
    cmp ax,14
    jg HC_NotStomp

    push bx
    call HeroStompEnemy
    jmp HC_Done

HC_NotStomp:
    cmp byte [en_state+bx],EN_SHELL
    je HC_KickShell

    cmp byte [en_state+bx],EN_SLIDE
    je HC_StopSlide

    jmp HC_Hurt

HC_KickShell:
    push bx
    call KickShell
    jmp HC_Done

HC_StopSlide:
    ; Mario safely stops a moving shell by touching it
    mov byte [en_state+bx],EN_SHELL
    mov byte [en_grace+bx],SHELL_GRACE_TIME
    jmp HC_Done

HC_Hurt:
    cmp word [invuln_timer],0
    jne HC_Done
    call HurtHero

HC_Done:
    pop si
    pop bx
    pop ax
    pop bp
    ret 2

; HeroVsOne [BP+4] = index : rectangle test Mario <-> one enemy
HeroVsOne:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si

    mov bx,[bp+4]
    mov al,[en_state+bx]
    cmp al,EN_WALK
    je HV1_Test
    cmp al,EN_SHELL
    je HV1_Test
    cmp al,EN_SLIDE
    je HV1_Test
    jmp HV1_Done
HV1_Test:
    mov si,bx
    shl si,1
    mov ax,[hero_x]
    add ax,2
    mov cx,[hero_y]
    mov dx,16
    cmp byte [hero_hp],SUPER_HP
    jne HV1_Rect
    sub cx,16
    mov dx,32
HV1_Rect:
    push word 16                    ; enemy h
    push word 16                    ; enemy w
    push word [en_y+si]
    push word [en_x+si]
    push dx                         ; Mario h
    push word 12                    ; Mario w (hitbox ~12 wide)
    push cx
    push ax
    call RectOverlap
    jnc HV1_Done
    push bx
    call HeroEnemyContact
HV1_Done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

; HeroVsEnemies : Mario against the whole enemy table
HeroVsEnemies:
    push ax
    push bx
    mov byte [bounce_pend],0        ; NEW
    xor bx,bx
HV_Loop:
    cmp bx,[enemy_count]
    jae HV_Apply
    push bx
    call HeroVsOne
    inc bx
    jmp HV_Loop
HV_Apply:                           ; NEW: apply the bounce once, after all enemies
    cmp byte [bounce_pend],0
    je HV_Done
    mov ax,[bounce_y]
    mov [hero_y],ax
    mov ax,[bounce_vy]
    mov [hero_velocity_y],ax
    mov byte [hero_on_ground],0
    mov byte [bounce_pend],0
HV_Done:
    pop bx
    pop ax
    ret


; CheckPitDeath : your MoveHeroY silently resets Mario when he falls
; into a pit (x jumps back to 32, camera 0). Detect that jump here
; and turn it into a real death.
CheckPitDeath:
    cmp word [camera_x],0
    jne CPD_No
    cmp word [hero_x],32
    jne CPD_No
    cmp word [prev_hero_x],48
    jbe CPD_No
    mov byte [need_die],1
    mov byte [death_pit],1
CPD_No:
    ret

; =====================================================
; DRAWING OF MARIO (blinking while invulnerable)
; =====================================================
DrawHero:
    push ax
    push bx
    push dx

    cmp byte [hero_hidden],0
    jne DH_Done
    cmp word [invuln_timer],0
    je DH_Show
    test word [invuln_timer],1      ; blink on alternate frames
    jnz DH_Done
DH_Show:
    mov ax,[hero_x]
    call EntityScreenX
    jc DH_Done

    xor bx,bx
    mov bl,[hero_direction]
    push bx                         ; flags (1 = mirror)

    cmp byte [hero_hp],SUPER_HP
    je DH_Super

    cmp byte [hero_on_ground],0
    je DH_SmallJump
    cmp byte [hero_anim_frame],0
    je DH_SmallStand
    push word Mario_Run
    jmp DH_SmallDraw
DH_SmallJump:
    push word Mario_Jump
    jmp DH_SmallDraw
DH_SmallStand:
    push word Mario_Stand
DH_SmallDraw:
    push word [hero_y]
    push ax
    call DrawSprite
    jmp DH_Done

DH_Super:
    cmp byte [hero_on_ground],0
    je DH_SuperJump
    cmp byte [hero_anim_frame],0
    je DH_SuperStand
    push word SuperMario_Run
    jmp DH_SuperDraw
DH_SuperJump:
    push word SuperMario_Jump
    jmp DH_SuperDraw
DH_SuperStand:
    push word SuperMario_Stand
DH_SuperDraw:
    mov dx,[hero_y]
    sub dx,16
    push dx
    push ax
    call DrawTallSprite
DH_Done:
    pop dx
    pop bx
    pop ax
    ret

; Small Mario in the jumping pose (death animation)
DrawDyingMario:
    push ax
    mov ax,[hero_x]
    call EntityScreenX
    jc DDM_Done
    push word SPRITE_NORMAL
    push word Mario_Jump
    push word [hero_y]
    push ax
    call DrawSprite
DDM_Done:
    pop ax
    ret

; Whole game picture for the PLAYING / PAUSED / WIN states
DrawGameFrame:
    call ClearBuffer
    call DrawMap
    call DrawPopupCoin
    call DrawMushroom
    call SyncEnemies
    call DrawEnemies
    call DrawEnemyExtras
    call DrawHero
     call DrawPopups              ; <<< NEW
    call DrawHUD
    ret

; =====================================================
; MODULE 15: RESETLEVEL / NEWGAME / WAITRELEASE / GOTOTITLE
; =====================================================
ResetLevel:
    call ResetMap
    call ResetCamera                ; camera 0, hero_x = 32
    call ResetClock                 ; 300 seconds
    call ResetEnemies
    mov word [hero_y],144
    mov word [hero_velocity_y],0
    mov byte [hero_on_ground],1
    mov byte [hero_direction],0
    mov byte [hero_anim_frame],0
    mov byte [hero_hp],SMALL_HP
    mov word [invuln_timer],0
    mov byte [stomp_chain],0
    mov byte [mushroom_active],0
    mov byte [level_won],0
    mov byte [game_status],0
    mov byte [mario_dying],0
    mov byte [game_paused],0
    mov byte [need_die],0
    mov byte [death_pit],0
    mov byte [hero_hidden],0
    mov byte [win_phase],0
    mov word [prev_hero_x],32
    mov word [prev_camera],0
     call ResetPopups             ; <<< NEW
    ret

NewGame:
    mov word [score_low],0
    mov word [score_high],0
    mov word [coins],0
    mov byte [hero_lives],STARTING_LIVES
    call ResetLevel
    ret

; WaitRelease [BP+4] = scan code : waits until that key is released
WaitRelease:
    push bp
    mov bp,sp
    push bx
    mov bx,[bp+4]
WR_Loop:
    cmp byte [key_state+bx],0
    jne WR_Loop
    pop bx
    pop bp
    ret 2

; GoToTitle [BP+4] = scan code of the key that caused it (waits for release)
GoToTitle:
    push bp
    mov bp,sp
    mov byte [game_state],ST_TITLE
    mov byte [game_paused],0
    mov byte [menu_sel],0
    push word [bp+4]
    call WaitRelease
    pop bp
    ret 2

; =====================================================
; MODULE 15: DEATH SEQUENCE (Section 5.8)
; =====================================================
BeginDeath:
    push ax
    mov byte [need_die],0
    mov byte [mario_dying],1        ; freezes the clock (TimerISR)
    mov byte [hero_hp],SMALL_HP
    mov word [invuln_timer],0
    mov byte [hero_hidden],0
    mov byte [game_state],ST_DYING
    mov word [death_vy],-13         ; hop of about 48 pixels
    cmp byte [death_pit],0
    je BD_Done
    ; pit death: show the fall where it happened, no upward hop
    mov ax,[prev_camera]
    mov [camera_x],ax
    mov ax,[prev_hero_x]
    mov [hero_x],ax
    mov word [hero_y],176
    mov word [death_vy],0
    mov ax,[camera_x]
    shr ax,4
    mov [map_start_col],ax
    mov ax,[camera_x]
    and ax,15
    mov [camera_offset],ax
BD_Done:
    pop ax
    ret

FinishDeath:
    dec byte [hero_lives]
    jnz FD_More
    mov byte [game_state],ST_GAMEOVER
    ret
FD_More:
    mov byte [game_state],ST_LIFELOST
    mov word [state_timer],36       ; about 2 seconds
    ret

; =====================================================
; MODULE 15: WIN SEQUENCE (Section 5.11)
; Your CheckLiquidAtPoint already added (160-hero_y)*10 when the pole
; was touched. BeginWin removes exactly that and adds the zone points
; of Section 5.4 (5000/2000/800/400/100) instead.
; =====================================================
BeginWin:
    push ax
    push bx
    push dx

    mov ax,160
    sub ax,[hero_y]
    jnc BW_Pos
    xor ax,ax
BW_Pos:
    mov bx,10
    mul bx
    sub [score_low],ax
    sbb word [score_high],0

    mov ax,[hero_y]                 ; map row of Mario's feet
    add ax,15
    shr ax,4
    mov bx,5000
    cmp ax,3
    jbe BW_Add
    mov bx,2000
    cmp ax,4
    je BW_Add
    mov bx,800
    cmp ax,5
    je BW_Add
    mov bx,400
    cmp ax,7
    jbe BW_Add
    mov bx,100
BW_Add:
    mov ax,bx
    call AddScore

    mov word [hero_x],929           ; snap to the pole
    mov word [hero_velocity_x],0
    mov word [hero_velocity_y],0
    mov byte [hero_on_ground],0
    mov byte [win_phase],0
    mov byte [game_state],ST_WIN

    pop dx
    pop bx
    pop ax
    ret

; Time left x 50 added to the score, then Level Complete screen
FinishWin:
    push ax
    push bx
    push dx
    mov ax,[game_clock]
    mov [final_time],ax
    mov bx,50
    mul bx
    mov [bonus_pts],ax
    call AddScore
    call ClampScore
    mov byte [game_state],ST_LEVELDONE
    pop dx
    pop bx
    pop ax
    ret

; =====================================================
; MODULE 14: SCREEN HELPERS
; =====================================================

; DrawScreenFrame [BP+4] = background colour (clears buffer, border)
DrawScreenFrame:
    push bp
    mov bp,sp
    call ClearBuffer
    push word 14
    push word 188
    push word 308
    push word 6
    push word 6
    call FillRect
    push word [bp+4]
    push word 182
    push word 302
    push word 9
    push word 9
    call FillRect
    pop bp
    ret 2

DrawTitleScreen:
    push ax
    call ClearBuffer

    push word COLOR_SKY             ; sky
    push word 200
    push word 320
    push word 0
    push word 0
    call FillRect

    push word 6                     ; ground
    push word 40
    push word 320
    push word 160
    push word 0
    call FillRect
    push word 2                     ; grass line
    push word 6
    push word 320
    push word 160
    push word 0
    call FillRect

    push word 0                     ; title shadow
    push word str_title
    push word 41
    push word 89
    call DrawText
    push word 14                    ; title
    push word str_title
    push word 40
    push word 88
    call DrawText

    push word 15
    push word str_start
    push word 90
    push word 120
    call DrawText
    push word 15
    push word str_exit
    push word 106
    push word 120
    call DrawText

    mov ax,90                       ; selection marker
    cmp byte [menu_sel],0
    je TS_Mark
    mov ax,106
TS_Mark:
    push word 14
    push word '>'
    push ax
    push word 104
    call DrawChar

    push word 0
    push word str_keys
    push word 128
    push word 100
    call DrawText

    push word 15
    push word str_team1
    push word 170
    push word 48
    call DrawText
    push word 15
    push word str_team2
    push word 184
    push word 48
    call DrawText

    push word SPRITE_NORMAL
    push word Mario_Stand
    push word 144
    push word 48
    call DrawSprite
    push word SPRITE_NORMAL
    push word Goomba_Walk
    push word 144
    push word 256
    call DrawSprite

    pop ax
    ret

; =====================================================
; MODULE 14: STATE MACHINE  (entered with "jmp GameStates")
; =====================================================
GameStates:
    call InitFont
    mov byte [game_state],ST_TITLE
    mov byte [menu_sel],0

GS_Loop:
GS_Wait:
    mov ax,[game_ticks]             ; one frame per timer tick
    cmp ax,[last_tick]
    je GS_Wait
    mov [last_tick],ax

    xor bx,bx
    mov bl,[game_state]
    shl bx,1
    jmp word [StateTable+bx]        ; indexed jump through the table

; ---------------------------------------------------------------- TITLE
ST_TitleFrame:
    mov byte [game_paused],0
    cmp byte [key_state+KEY_UP],1
    jne TF_NoUp
    mov byte [menu_sel],0
TF_NoUp:
    cmp byte [key_state+KEY_DOWN],1
    jne TF_NoDown
    mov byte [menu_sel],1
TF_NoDown:
    cmp byte [key_state+KEY_ESCAPE],1
    jne TF_NoEsc
    mov byte [game_state],ST_EXIT
    jmp GS_Loop
TF_NoEsc:
    cmp byte [key_state+KEY_ENTER],1
    jne TF_Draw
    cmp byte [menu_sel],0
    jne TF_Exit
    call NewGame
    mov byte [game_state],ST_PLAYING
    push word KEY_ENTER
    call WaitRelease
    jmp GS_Loop
TF_Exit:
    mov byte [game_state],ST_EXIT
    jmp GS_Loop
TF_Draw:
    call DrawTitleScreen
    call PresentFrame
    jmp GS_Loop

; -------------------------------------------------------------- PLAYING
; Frame order of Section 5.13
ST_PlayFrame:
    cmp byte [key_state+KEY_ESCAPE],1
    jne SP_NoEsc
    push word KEY_ESCAPE
    call GoToTitle
    jmp GS_Loop
SP_NoEsc:
    cmp byte [game_paused],1
    jne SP_Run
    mov byte [game_state],ST_PAUSED
    jmp GS_Loop
SP_Run:
    cmp word [game_clock],0         ; clock reached 0 -> Mario dies
    jne SP_Update
    mov byte [death_pit],0
    call BeginDeath
    jmp GS_Loop
SP_Update:
    mov ax,[hero_x]
    mov [prev_hero_x],ax
    mov ax,[camera_x]
    mov [prev_camera],ax

    call MoveHeroX                  ; 3. Mario
    call MoveHeroY
    call CheckPitDeath

    cmp byte [need_die],1
    jne SP_NoPit
    call BeginDeath
    jmp GS_Loop
SP_NoPit:
    call CheckLiquidInteractions    ; coins + flag pole
    cmp byte [level_won],1
    jne SP_NotWon
    call BeginWin
    jmp GS_Loop
SP_NotWon:
    call UpdateMushroom             ; 4. mushroom + enemies
    call UpdatePopupCoin
     call UpdatePopups            ; <<< NEW
    call UpdateEnemies
    call HeroVsEnemies              ; 5. stomp / hurt / kick
    cmp byte [need_die],1
    jne SP_Alive
    mov byte [death_pit],0
    call BeginDeath
    jmp GS_Loop
SP_Alive:
    cmp word [invuln_timer],0       ; 6. timers
    je SP_NoInv
    dec word [invuln_timer]
SP_NoInv:
    cmp byte [hero_on_ground],1
    jne SP_NoChain
    mov byte [stomp_chain],0        ; landing resets the chain
SP_NoChain:
    call CheckCoinLife              ; 100 coins = 1 life
    call UpdateCamera               ; 8. camera
    call DrawGameFrame              ; 9. draw into frame buffer
    call PresentFrame               ; 10. copy to video memory
    jmp GS_Loop

; --------------------------------------------------------------- PAUSED
ST_PausedFrame:
    cmp byte [key_state+KEY_ESCAPE],1
    jne PA_NoEsc
    push word KEY_ESCAPE
    call GoToTitle
    jmp GS_Loop
PA_NoEsc:
    cmp byte [game_paused],0
    jne PA_Stay
    mov byte [game_state],ST_PLAYING
    jmp GS_Loop
PA_Stay:
    call DrawGameFrame
    push word COLOR_BLACK
    push word 32
    push word 80
    push word 84
    push word 120
    call FillRect
    push word 14
    push word str_paused
    push word 96
    push word 136
    call DrawText
    call PresentFrame
    jmp GS_Loop

; ---------------------------------------------------------------- DYING
ST_DyingFrame:
    mov ax,[death_vy]
    add [hero_y],ax
    cmp word [death_vy],14
    jge DY_NoAcc
    add word [death_vy],2           ; gravity
DY_NoAcc:
    call ClearBuffer
    call DrawMap
    call DrawMushroom
    call SyncEnemies
    call DrawEnemies
    call DrawEnemyExtras
    call DrawDyingMario
    call DrawHUD
    call PresentFrame
    cmp word [hero_y],200
    jl DY_Stay
    call FinishDeath
DY_Stay:
    jmp GS_Loop

; ------------------------------------------------------------ LIFE LOST
ST_LifeLostFrame:
    call ClearBuffer
    push word 15
    push word str_world
    push word 72
    push word 112
    call DrawText
    push word 15
    push word str_world_v
    push word 72
    push word 160
    call DrawText

    push word SPRITE_NORMAL
    push word Mario_Stand
    push word 100
    push word 124
    call DrawSprite
    push word 15
    push word 'x'
    push word 104
    push word 152
    call DrawChar
    xor ax,ax
    mov al,[hero_lives]
    push word 15
    push word 2
    push ax
    push word 104
    push word 164
    call DrawNumber

    call PresentFrame
    dec word [state_timer]
    jnz LL_Stay
    call ResetLevel
    mov byte [game_state],ST_PLAYING
LL_Stay:
    jmp GS_Loop

; ----------------------------------------------------------- WIN SEQUENCE
ST_WinFrame:
    cmp byte [win_phase],0
    jne WN_Phase1
    mov ax,[hero_y]                 ; slide down the pole
    add ax,6
    cmp ax,144
    jb WN_Store
    mov ax,144
    mov byte [win_phase],1
    mov word [state_timer],18       ; about 1 second
    mov byte [hero_on_ground],1

WN_Store:
    mov [hero_y],ax
    jmp WN_Draw
WN_Phase1:
    dec word [state_timer]
    jnz WN_Draw
    call FinishWin
    jmp GS_Loop
WN_Draw:
    call DrawGameFrame
    call PresentFrame
    jmp GS_Loop

; ------------------------------------------------------- LEVEL COMPLETE
ST_LevelDoneFrame:
    push word 1
    call DrawScreenFrame

    push word 14
    push word str_complete
    push word 36
    push word 104
    call DrawText

    push word 15
    push word str_score
    push word 70
    push word 80
    call DrawText
    push word 14
    push word 70
    push word 200
    call DrawScore

    push word 15
    push word str_coins
    push word 90
    push word 80
    call DrawText
    push word 14
    push word 2
    push word [coins]
    push word 90
    push word 200
    call DrawNumber

    push word 15
    push word str_timeleft
    push word 110
    push word 80
    call DrawText
    push word 14
    push word 3
    push word [final_time]
    push word 110
    push word 200
    call DrawNumber

    push word 15
    push word str_bonus
    push word 130
    push word 80
    call DrawText
    push word 14
    push word 5
    push word [bonus_pts]
    push word 130
    push word 200
    call DrawNumber

    push word 15
    push word str_press
    push word 160
    push word 116
    call DrawText

    call PresentFrame
    cmp byte [key_state+KEY_ENTER],1
    jne LD_Stay
    push word KEY_ENTER
    call GoToTitle
LD_Stay:
    jmp GS_Loop

; ------------------------------------------------------------ GAME OVER
ST_GameOverFrame:
    push word 4
    call DrawScreenFrame

    push word 14
    push word str_gameover
    push word 50
    push word 124
    call DrawText
    push word 15
    push word str_final
    push word 90
    push word 116
    call DrawText
    push word 14
    push word 110
    push word 136
    call DrawScore
    push word 15
    push word str_press
    push word 150
    push word 116
    call DrawText

    call PresentFrame
    cmp byte [key_state+KEY_ENTER],1
    jne GO_Stay
    push word KEY_ENTER
    call GoToTitle
GO_Stay:
    jmp GS_Loop

; ---------------------------- EXIT
; ExitGame (your code) restores keyboard + timer vectors, text mode, DOS.
ST_ExitFrame:
    jmp ExitGame

    ; ================= SCORE POPUPS (new) =================
POPUP_MAX       equ 4
POPUP_LIFE      equ 24                 ; frames visible (~1.3 s)

last_award:     dw 0                   ; filled by AddScore
pop_pts:        dw 0,0,0,0
pop_x:          dw 0,0,0,0             ; world X
pop_y:          dw 0,0,0,0             ; screen Y
pop_life:       db 0,0,0,0

; AX = points, BX = world x, DX = y.  Preserves all registers.
SpawnPopup:
    push cx
    push si
    push di
    xor si,si
    mov cx,POPUP_MAX
SPU_Find:
    cmp byte [pop_life+si],0
    je SPU_Got
    inc si
    loop SPU_Find
    xor si,si                          ; all busy -> reuse slot 0
SPU_Got:
    mov di,si
    shl di,1
    mov [pop_pts+di],ax
    mov [pop_x+di],bx
    mov [pop_y+di],dx
    mov byte [pop_life+si],POPUP_LIFE
    pop di
    pop si
    pop cx
    ret

; [BP+4] = enemy index. Shows [last_award] above that enemy, then clears it.
AwardAtEnemy:
    push bp
    mov bp,sp
    push ax
    push bx
    push dx
    push si
    mov si,[bp+4]
    shl si,1
    mov ax,[last_award]
    or ax,ax
    jz AAE_Done
    mov bx,[en_x+si]
    mov dx,[en_y+si]
    sub dx,20                          ; above the head
    call SpawnPopup
AAE_Done:
    mov word [last_award],0
    pop si
    pop dx
    pop bx
    pop ax
    pop bp
    ret 2

UpdatePopups:
    push si
    push di
    xor si,si
UPU_Loop:
    cmp byte [pop_life+si],0
    je UPU_Next
    dec byte [pop_life+si]
    mov di,si
    shl di,1
    sub word [pop_y+di],1              ; float upward
UPU_Next:
    inc si
    cmp si,POPUP_MAX
    jb UPU_Loop
    pop di
    pop si
    ret

DrawPopups:
    push ax
    push bx
    push cx
    push si
    push di
    xor si,si
DPU_Loop:
    cmp byte [pop_life+si],0
    je DPU_Next
    mov di,si
    shl di,1
    mov ax,[pop_x+di]
    call EntityScreenX
    jc DPU_Next
    mov bx,ax                          ; BX = screen x
    mov ax,[pop_pts+di]
    mov cx,2                           ; digits: 50 / 200 / 1000
    cmp ax,100
    jb DPU_Draw
    mov cx,3
    cmp ax,1000
    jb DPU_Draw
    mov cx,4
DPU_Draw:
    push word 15                       ; colour
    push cx                            ; digits
    push ax                            ; value
    push word [pop_y+di]
    push bx
    call DrawNumber
DPU_Next:
    inc si
    cmp si,POPUP_MAX
    jb DPU_Loop
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret

ResetPopups:
    push si
    xor si,si
RP_Loop:
    mov byte [pop_life+si],0
    inc si
    cmp si,POPUP_MAX
    jb RP_Loop
    mov word [last_award],0
    pop si
    ret
    ;============================
; ============================= END INSERT =========
; =====================================================
; PROGRAM START
; =====================================================

start:

    ; Initialize our program stack

    cli

    mov ax,cs
    mov ss,ax
    mov sp,program_stack_top

    sti

    ; Initialize data segment

    push cs
    pop ds

    ; Allocate off-screen frame buffer

    call AllocateFrameBuffer
jnc MemoryOK
    jmp NoMemory
MemoryOK:
    ; Switch to VGA graphics mode

    mov ax,VIDEO_MODE
    int 10h

    ; Initialize game

    call ResetMap
    call ResetCamera
    call ResetClock
    ; Install interrupts

    call InstallKeyboard
    call InstallTimer
;==========================
jmp GameStates
; =====================================================
; MAIN GAME LOOP
; =====================================================

MainLoop:

    ; Wait until a new timer tick arrives

WaitTick:

    mov ax,[game_ticks]

    cmp ax,[last_tick]
    je WaitTick

    mov [last_tick],ax

    ; Check ESC key
    cmp byte [key_state+KEY_ESCAPE],1
jne NoExit
jmp ExitGame
NoExit:
CheckPaused:

    ; Freeze world updates while paused (still redraws frame)
    cmp byte [game_paused],1
    je RenderFrame

    ; Section 5.10: When clock reaches 0, Mario dies regardless of health
    cmp word [game_clock],0
    jne NoTimeExpired
jmp TimeExpired
NoTimeExpired:
call MoveHeroX
    call MoveHeroY
    call CheckLiquidInteractions
    call UpdateMushroom
call UpdatePopupCoin

    call UpdateCamera
RenderFrame:
    call ClearBuffer
    call DrawMap
    call DrawMushroom
   call DrawPopupCoin
    call DrawEnemies

    mov ax,[hero_x]
    call EntityScreenX
    jc SkipHero

    xor bx,bx
    mov bl,[hero_direction]
    push bx

    cmp byte [hero_hp],SUPER_HP
    je DrawSuperMario

    cmp byte [hero_on_ground],0
    je DrawMarioJumpFrame
    cmp byte [hero_anim_frame],0
    je DrawMarioStandFrame
    push word Mario_Run
    jmp DrawSmallMarioExec

DrawMarioJumpFrame:
    push word Mario_Jump
    jmp DrawSmallMarioExec

DrawMarioStandFrame:
    push word Mario_Stand

DrawSmallMarioExec:
    push word [hero_y]
    push ax
    call DrawSprite
    jmp SkipHero

DrawSuperMario:
    cmp byte [hero_on_ground],0
    je DrawSuperJumpFrame
    cmp byte [hero_anim_frame],0
    je DrawSuperStandFrame
    push word SuperMario_Run
    jmp DrawSuperExec

DrawSuperJumpFrame:
    push word SuperMario_Jump
    jmp DrawSuperExec

DrawSuperStandFrame:
    push word SuperMario_Stand

DrawSuperExec:
    mov dx,[hero_y]
    sub dx,16
    push dx
    push ax
    call DrawTallSprite

SkipHero:

    ; ---------------------------------
    ; DISPLAY COMPLETED FRAME
    ; ---------------------------------

    call PresentFrame

    jmp MainLoop
; =====================================================
; TIME EXPIRED
; =====================================================

TimeExpired:

    call MarioDie
    jmp ExitGame

MarioDie:

    ; Freeze timer immediately while Mario is dying (Section 5.10)
    mov byte [mario_dying],1
    mov byte [game_status],2

    ; TODO (Section 5.8):
    ; 1. Play death animation / upward hop
    ; 2. Decrement hero_lives; if 0 -> Game Over screen
    ; 3. Otherwise reset hero_hp = SMALL_HP, ResetMap, ResetCamera,
    ;    call ResetClock (starts new life at 300), and clear mario_dying = 0
    ret
; =====================================================
; MEMORY ALLOCATION ERROR
; =====================================================

NoMemory:

    mov ax,4C01h
    int 21h

; =====================================================
; EXIT GAME
; =====================================================

ExitGame:

    ; Restore original interrupts

    call RestoreInterrupts

    ; Return to text mode

    mov ax,TEXT_MODE
    int 10h

    ; Return to DOS

    mov ax,4C00h
    int 21h

program_end:
