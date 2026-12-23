#!/usr/bin/env python3
"""Author-owned 24dp icon outlines; no external icon library.
Build vector sources, transparent raster previews, and a Flutter icon font.
Requires Inkscape, fonttools, svgpathtools. Does NOT invoke Flutter or build APK.
"""
from pathlib import Path
import math, json, subprocess, re, sys, os
from collections import OrderedDict
from svgpathtools import parse_path
from fontTools.svgLib.path import SVGPath
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.fontBuilder import FontBuilder
from fontTools.ttLib import TTFont

HERE=Path(__file__).resolve().parent
APP=HERE.parent.parent
OUT=Path(sys.argv[1]) if len(sys.argv)>1 else HERE/'output'
VECTOR=OUT/'SVG'; PNG=OUT/'PNG'; OUT.mkdir(parents=True,exist_ok=True)
VECTOR.mkdir(exist_ok=True); PNG.mkdir(exist_ok=True)
WORK=OUT/'_outlines'; WORK.mkdir(exist_ok=True)
FONT=APP/'assets/fonts/MamaJourneyIcons.ttf'; FONT.parent.mkdir(parents=True,exist_ok=True)
INK='#3D174D'; CORAL='#D33D82'; MUTED='#76637F'; PURPLE='#7938BB'
SW=1.85
icons=OrderedDict()
groups=OrderedDict()
labels={}
def path(d,w=SW): return f'<path d="{d}" fill="none" stroke="currentColor" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def filled(d): return f'<path d="{d}" fill="currentColor"/>'
def circle(x,y,r,solid=False,w=SW): return f'<circle cx="{x}" cy="{y}" r="{r}" '+('fill="currentColor"/>' if solid else f'fill="none" stroke="currentColor" stroke-width="{w}"/>')
def rect(x,y,w,h,r,solid=False,stroke=SW):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" '+('fill="currentColor"/>' if solid else f'fill="none" stroke="currentColor" stroke-width="{stroke}"/>')
def ellipse(x,y,rx,ry,w=SW): return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="none" stroke="currentColor" stroke-width="{w}"/>'
def heart(cx,cy,s=1):
    # Quadratic/cubic geometry intentionally soft, not a stock icon.
    def f(x,y): return f'{cx+x*s:.3f} {cy+y*s:.3f}'
    return f'M {f(0,3.8)} C {f(-1.45,2.75)} {f(-4.25,.7)} {f(-4.25,-1.5)} C {f(-4.25,-4.1)} {f(-1.3,-4.65)} {f(0,-2.55)} C {f(1.3,-4.65)} {f(4.25,-4.1)} {f(4.25,-1.5)} C {f(4.25,.7)} {f(1.45,2.75)} {f(0,3.8)} Z'
def compound(outer,*holes):
    sign=parse_path(outer).area()
    data=outer
    for h in holes:
        hp=parse_path(h)
        if hp.area()*sign>0: hp=hp.reversed()
        data+=' '+hp.d()
    return f'<path d="{data}" fill="currentColor" fill-rule="nonzero"/>'
def reg(name,label,group,*shapes):
    assert name not in icons
    icons[name]=''.join(shapes); labels[name]=label;groups.setdefault(group,[]).append(name)
nav='Navigation'
home='M3.6 10.6 Q3.3 9.6 4.2 8.9 L10.9 3.6 Q12 2.7 13.1 3.6 L19.8 8.9 Q20.7 9.6 20.4 10.6 L20.4 18.1 Q20.4 20.5 18 20.5 H6 Q3.6 20.5 3.6 18.1 Z'
reg('today','Today',nav,path(home),path(heart(12,13.5,.68),1.7))
reg('todaySelected','Today · active',nav,compound(home,heart(12,13.5,.8)))
cal='M5.7 5 H18.3 Q20.5 5 20.5 7.2 V18.2 Q20.5 20.4 18.3 20.4 H5.7 Q3.5 20.4 3.5 18.2 V7.2 Q3.5 5 5.7 5 Z'
reg('calendar','Calendar',nav,path(cal),path('M7.5 3 V7 M16.5 3 V7 M3.8 9.4 H20.2'),path(heart(12,14.9,.62),1.65))
reg('calendarSelected','Calendar · active',nav,compound(cal,heart(12,15,.76),'M3.7 8.4 H20.3 V10.1 H3.7Z'),path('M7.5 3 V7 M16.5 3 V7',2.25))
# Rounded toolbox grid with a heart tile; no generic heart-only navigation.
reg('tools','Tools',nav,rect(3.4,3.5,7,7,2.15),path(heart(17.1,7.35,.76),1.7),rect(3.4,13.5,7,7,2.15),rect(13.6,13.5,7,7,2.15))
reg('toolsSelected','Tools · active',nav,rect(3.4,3.5,7,7,2.15,True),filled(heart(17.1,7.35,.91)),rect(3.4,13.5,7,7,2.15,True),rect(13.6,13.5,7,7,2.15,True))
book='M12 6.15 C9.5 3.75 5.3 3.5 3.1 5.05 V18.55 C5.6 17.1 9.2 17.6 12 20 C14.8 17.6 18.4 17.1 20.9 18.55 V5.05 C18.7 3.5 14.5 3.75 12 6.15 Z'
reg('learn','Learn',nav,path(book),path('M12 6.25 V19.1 M6.2 9.2 C7.3 9 8.3 9.2 9.25 9.7 M6.2 12.8 C7.3 12.6 8.3 12.8 9.25 13.3',1.6),path(heart(16.7,10.6,.42),1.45))
reg('learnSelected','Learn · active',nav,compound(book,'M11.1 6.1 H12.9 V19 H11.1Z','M5.8 8.7 Q7.5 8.45 9.3 9.3 L9 10.65 Q7.4 9.9 5.8 10.1Z','M5.8 12.5 Q7.5 12.25 9.3 13.1 L9 14.45 Q7.4 13.7 5.8 13.9Z',heart(16.8,11.1,.47)))
body='M3.8 19.5 V18.5 C3.8 15 7.7 13.3 12 13.3 C16.3 13.3 20.2 15 20.2 18.5 V19.5 Q20.2 20.8 18.9 20.8 H5.1 Q3.8 20.8 3.8 19.5Z'
reg('profile','Profile',nav,circle(12,7.05,3.65),path(body),path(heart(12,17.1,.4),1.35))
reg('profileSelected','Profile · active',nav,circle(12,7.05,3.95,True),compound(body,heart(12,17.25,.57)))
settings='Settings & privacy'
# Eight rounded lobes of an original gear silhouette; not a stock path.
gear='M10 3.3 Q12 2.5 14 3.3 L14.5 5.5 Q15.6 6 16.6 6.7 L18.7 5.9 Q20.2 7.25 20.7 9.2 L18.9 10.7 Q19.1 12 18.9 13.3 L20.7 14.8 Q20.2 16.75 18.7 18.1 L16.6 17.3 Q15.6 18 14.5 18.5 L14 20.7 Q12 21.5 10 20.7 L9.5 18.5 Q8.4 18 7.4 17.3 L5.3 18.1 Q3.8 16.75 3.3 14.8 L5.1 13.3 Q4.9 12 5.1 10.7 L3.3 9.2 Q3.8 7.25 5.3 5.9 L7.4 6.7 Q8.4 6 9.5 5.5Z'
reg('settings','Settings',settings,path(gear),circle(12,12,3.3))
reg('profileEdit','Edit profile',settings,circle(9.1,6.5,3.25),path('M3.5 18.7 V17.4 C3.5 14.6 6 13 9 13 H10.5 M12.2 19.8 L12.8 16.3 18.8 10.3 Q19.6 9.5 20.4 10.3 L21.4 11.3 Q22.2 12.1 21.4 12.9 L15.4 18.9Z M17.5 11.7 L20 14.2'))
reg('language','Language',settings,circle(12,12,8.65),path('M3.5 12 H20.5 M12 3.4 C8.4 6.3 8.4 17.7 12 20.6 M12 3.4 C15.6 6.3 15.6 17.7 12 20.6 M5.3 6.9 Q12 9.1 18.7 6.9 M5.3 17.1 Q12 14.9 18.7 17.1',1.5))
reg('privacy','Privacy',settings,rect(4.6,9.2,14.8,11.4,2.55),path('M7.5 9.2 V7.1 A4.5 4.5 0 0 1 16.5 7.1 V9.2'),path(heart(12,14.5,.48),1.6))
reg('device','Device storage',settings,rect(6,2.9,12,18.2,2.5),path('M9.5 5.75 H14.5 M10.3 18.2 H13.7',1.55),path(heart(12,12.1,.62),1.65))
reg('eraseData','Erase data',settings,path('M5.6 7.2 L6.7 19 Q6.9 20.5 8.4 20.5 H15.6 Q17.1 20.5 17.3 19 L18.4 7.2 M3.9 7.2 H20.1 M9 7.2 V4.9 Q9 3.8 10.2 3.8 H13.8 Q15 3.8 15 4.9 V7.2 M9.6 12.2 L14.4 17 M14.4 12.2 L9.6 17'))
bell='M4.4 16.8 C6.1 15.8 6.4 13.9 6.4 11 V9.2 A5.6 5.6 0 0 1 17.6 9.2 V11 C17.6 13.9 17.9 15.8 19.6 16.8 Q19.9 18 18.7 18 H5.3 Q4.1 18 4.4 16.8Z'
reg('notification','Notification',settings,path(bell),path('M9.4 20 Q12 22 14.6 20'))
reg('notificationOff','Mute notifications',settings,path('M6.7 9.1 V8.9 A5.3 5.3 0 0 1 16.2 5.7 M17.5 11.4 C17.6 14 18.2 16 19.6 16.8 Q19.9 18 18.7 18 H5.3 Q4.1 18 4.4 16.8 Q6 15.8 6.2 13.1 M9.4 20 Q12 22 14.6 20 M3.4 3.4 L20.6 20.6'))
reg('help','Help',settings,circle(12,12,8.7),path('M9.1 8.7 C9.1 6.9 10.5 6.2 12.1 6.2 C14.1 6.2 15.2 7.3 15.2 8.8 C15.2 11 12 11 12 13.1'),circle(12,16.6,1.05,True))
reg('info','Information',settings,circle(12,12,8.7),path('M12 11 V16.3'),circle(12,7.7,1.05,True))
reg('shield','Safety',settings,path('M12 3.3 C14.6 5 17.2 5.5 20 5.85 V11.8 C20 16.1 17 19.5 12 21 C7 19.5 4 16.1 4 11.8 V5.85 C6.8 5.5 9.4 5 12 3.3Z'),path(heart(12,11.8,.67),1.65))
action='Actions & controls'
reg('add','Add',action,path('M12 5 V19 M5 12 H19',2.15))
reg('remove','Minus',action,path('M5 12 H19',2.15))
reg('close','Close',action,path('M6.3 6.3 L17.7 17.7 M17.7 6.3 L6.3 17.7',2.1))
reg('check','Check',action,path('M5.3 12.2 L9.9 16.7 L18.8 7.3',2.15))
reg('checkCircle','Checked',action,circle(12,12,8.65),path('M7.8 12.1 L10.6 14.9 L16.2 9.2',2))
reg('emptyCircle','Not checked',action,circle(12,12,8.65))
reg('addCircle','Add circle',action,circle(12,12,8.65),path('M12 8 V16 M8 12 H16',1.9))
reg('back','Back',action,path('M10.6 5.9 L4.5 12 L10.6 18.1 M4.7 12 H20',2.05))
reg('forward','Forward',action,path('M13.4 5.9 L19.5 12 L13.4 18.1 M4 12 H19.3',2.05))
reg('chevronLeft','Previous',action,path('M14.9 5.8 L8.6 12 L14.9 18.2',2.05))
reg('chevronRight','Next',action,path('M9.1 5.8 L15.4 12 L9.1 18.2',2.05))
reg('chevronDown','Expand',action,path('M5.8 9.1 L12 15.4 L18.2 9.1',2.05))
reg('chevronUp','Collapse',action,path('M5.8 14.9 L12 8.6 L18.2 14.9',2.05))
reg('search','Search',action,circle(10.6,10.6,6.6),path('M15.5 15.5 L20 20',2.1))
reg('edit','Edit',action,path('M4.2 19.8 L4.9 15.4 L15.7 4.6 Q16.6 3.7 17.5 4.6 L19.4 6.5 Q20.3 7.4 19.4 8.3 L8.6 19.1 Z M13.8 6.5 L17.5 10.2'))
reg('delete','Delete',action,path('M5.5 7.1 L6.6 19 Q6.7 20.4 8.2 20.4 H15.8 Q17.3 20.4 17.4 19 L18.5 7.1 M3.8 7.1 H20.2 M9 7.1 V4.9 Q9 3.8 10.2 3.8 H13.8 Q15 3.8 15 4.9 V7.1 M9.9 11 V16.8 M14.1 11 V16.8'))
reg('clock','Clock',action,circle(12,12,8.65),path('M12 6.7 V12.2 L15.7 14.4'))
reg('history','History',action,path('M4.15 10.25 A8.3 8.3 0 1 1 5.2 17.5 M4.15 5.5 V10.5 H9 M12 7.3 V12.2 L15.3 14.4'))
reg('pin','Location',action,path('M12 21 C9.7 18.6 5.3 14.4 5.3 10 A6.7 6.7 0 0 1 18.7 10 C18.7 14.4 14.3 18.6 12 21Z'),circle(12,9.9,2.35))
reg('note','Note',action,path('M6 3.5 H15.5 L19.9 7.9 V18.7 Q19.9 20.6 18 20.6 H6 Q4.1 20.6 4.1 18.7 V5.4 Q4.1 3.5 6 3.5 Z M15.5 3.5 V7.8 H19.9 M8 12 H16 M8 16 H14'))
reg('copy','Copy',action,rect(8,7,11.6,13.6,2.15),path('M5.5 16.5 H5.1 Q3.4 16.5 3.4 14.8 V5.1 Q3.4 3.4 5.1 3.4 H13.4 Q15.1 3.4 15.1 5.1 V5.5'))
reg('link','Link',action,path('M9.6 14.4 L14.4 9.6 M8.5 16.9 L7.3 18.1 A3.6 3.6 0 0 1 2.2 13 L6.7 8.5 A3.6 3.6 0 0 1 11.8 8.5 M15.5 7.1 L16.7 5.9 A3.6 3.6 0 0 1 21.8 11 L17.3 15.5 A3.6 3.6 0 0 1 12.2 15.5',1.75))
bookmark='M7.3 3.7 H16.7 Q18.4 3.7 18.4 5.5 V19.4 Q18.4 20.6 17.35 19.9 L12 16 L6.65 19.9 Q5.6 20.6 5.6 19.4 V5.5 Q5.6 3.7 7.3 3.7Z'
reg('bookmark','Bookmark',action,path(bookmark))
reg('bookmarkSelected','Bookmarked',action,filled(bookmark))
reg('filter','Filter',action,path('M3.6 3.9 H20.4 Q21 3.9 20.6 4.7 L14.3 12.1 V18.2 L9.7 20.8 V12.1 L3.4 4.7 Q3 3.9 3.6 3.9Z'))
reg('sliders','Adjust',action,path('M4 6.6 H7 M12.5 6.6 H20 M4 12 H13.2 M18.5 12 H20 M4 17.4 H9 M14.5 17.4 H20',1.75),circle(9.75,6.6,2.55,w=1.65),circle(15.85,12,2.55,w=1.65),circle(11.75,17.4,2.55,w=1.65))
reg('warning','Warning',action,path('M10.5 4.4 Q12 1.9 13.5 4.4 L21 17.5 Q22 19.7 19.5 19.7 H4.5 Q2 19.7 3 17.5 Z M12 8.4 V12.8'),circle(12,16.4,1.0,True))
reg('play','Start',action,circle(12,12,8.65),filled('M10 7.9 Q9.1 7.4 9.1 8.5 V15.5 Q9.1 16.6 10 16.1 L16.2 12.6 Q17.2 12 16.2 11.4Z'))
reg('stop','Stop',action,circle(12,12,8.65),rect(8.25,8.25,7.5,7.5,1.6,True))
reg('undo','Undo',action,path('M9 5 L4 10 L9 15 M4.2 10 H14 C18.2 10 20 12.2 20 15.1 C20 17.5 18 19 15.6 19'))
reg('save','Save',action,path('M5.5 3.7 H16.2 L20.3 7.8 V18.6 Q20.3 20.3 18.6 20.3 H5.4 Q3.7 20.3 3.7 18.6 V5.5 Q3.7 3.7 5.5 3.7 Z M7.3 3.7 V9 H15.9 V3.7 M7.3 20.3 V15 Q7.3 13.9 8.4 13.9 H15.6 Q16.7 13.9 16.7 15 V20.3'))
reg('inbox','Empty inbox',action,path('M5 5 H19 Q20 5 20.25 6.1 L22 13 V18.4 Q22 20 20.4 20 H3.6 Q2 20 2 18.4 V13 L3.75 6.1 Q4 5 5 5Z M2.2 13 H8.3 Q8.8 16 12 16 Q15.2 16 15.7 13 H21.8'))
reg('more','More',action,circle(5.6,12,1.5,True),circle(12,12,1.5,True),circle(18.4,12,1.5,True))
reg('share','Share',action,path('M8 11.2 L15.8 6.5 M8 12.8 L15.8 17.5'),circle(5.7,12,2.7),circle(18.3,5.3,2.7),circle(18.3,18.7,2.7))
features='Pregnancy & wellness'
reg('heart','Baby movement',features,path(heart(12,12,1.92)))
reg('health','Health check',features,path(heart(12,12,1.92)),path('M6.6 12 H9.4 L11 9.1 L13 14.7 L14.5 12 H17.5',1.55))
reg('footprints','Baby kicks',features,ellipse(7.4,12.7,2.45,4.8,1.65),circle(5.5,6.3,1.25),circle(8.25,5,1.3),ellipse(16.6,12.7,2.45,4.8,1.65),circle(18.5,6.3,1.25),circle(15.75,5,1.3))
reg('baby','Baby',features,path('M12 4.6 C7.2 4.6 4 8 4 12.7 C4 17.4 7.4 20.5 12 20.5 C16.6 20.5 20 17.4 20 12.7 C20 8.7 17.6 5.7 14.1 4.9 M12 4.6 C10.9 2.8 13.9 2.25 14.4 4.1 C15 5.9 12.8 7.1 11.3 6.5 M8.1 14.8 Q12 18.2 15.9 14.8'),circle(8.7,11.8,1,True),circle(15.3,11.8,1,True))
reg('weight','Weight',features,rect(3.1,4.1,17.8,16.6,3.4),path('M7.2 10.6 A4.8 4.8 0 0 1 16.8 10.6 H7.2 M12 10.35 L14.5 7.8',1.65),path('M7.9 15.2 V17 M16.1 15.2 V17',2.4))
reg('pulse','Blood pressure',features,rect(3,4.8,12.8,14.4,2.9),rect(5.8,7.2,7.2,6,1.1),path('M6.7 10.3 H8.3 L9.25 8.8 L10.2 11.7 L11.1 10.3 H12.1 M7.9 16.5 H10.9 M15.8 14.5 C20.7 14.5 20.7 17.5 19.2 19.2 M18.4 4.9 H20.5 Q21.4 4.9 21.4 5.8 V11.4 Q21.4 12.3 20.5 12.3 H18.4 Q17.5 12.3 17.5 11.4 V5.8 Q17.5 4.9 18.4 4.9Z',1.55))
reg('report','Health report',features,path('M4.4 4 V18.2 Q4.4 20 6.2 20 H20.6 M7.8 13.4 V17.1 M12.2 10.3 V17.1 M16.6 6.7 V17.1',2),path('M7.3 10.2 L12.1 7.8 L16.9 3.7 M14.1 3.7 H16.9 V6.5',1.6))
reg('diary','Diary',features,rect(5.2,3.6,14.2,16.8,2.6),path('M5.2 7.2 H3.5 M5.2 12 H3.5 M5.2 16.8 H3.5 M8.6 16.4 H15.2',1.75),path(heart(12.4,10.5,.65),1.6))
reg('checklist','Checklist',features,rect(5.2,5.5,14.1,15.1,2.2),rect(9.3,3.2,5.8,4.4,1.7),path('M8 11.5 L9.6 13 L11.9 10.5 M14 11.8 H16.6 M8 16.1 L9.6 17.6 L11.9 15.1 M14 16.4 H16.6',1.6))
reg('medication','Medication',features,path('M5.1 18.9 A4.7 4.7 0 0 1 5.1 12.25 L12.25 5.1 A4.7 4.7 0 0 1 18.9 11.75 L11.75 18.9 A4.7 4.7 0 0 1 5.1 18.9Z M8.7 8.7 L15.3 15.3'))
reg('labTest','Lab test',features,path('M5 4 H11 M6 4 V15 A2 2 0 0 0 10 15 V4 M14 4 H20 M15 4 V15 A2 2 0 0 0 19 15 V4 M3.8 12 H20.2 V19.7 H3.8Z M6.1 9.5 H9.9 M15.1 9.5 H18.9',1.65))
reg('medicalRecords','Medical records',features,path('M3 8.7 H8.3 L10 11 H21 V18.6 Q21 20.2 19.4 20.2 H4.6 Q3 20.2 3 18.6Z M6 8.6 V4.3 Q6 3 7.3 3 H17.2 Q18.5 3 18.5 4.3 V10.8 M9.3 6.4 H15.2 M12 13.2 V18 M9.6 15.6 H14.4',1.7))
reg('ultrasound','Ultrasound',features,rect(3,3.8,18,13.8,2.55),path('M9 20.6 H15 M12 17.7 V20.6 M7.4 7.2 L16.6 7.2 L17.5 12.5 Q12 16.2 6.5 12.5 Z',1.55),path('M12.6 9.25 Q15.5 8.6 15.2 11 Q14.7 13.4 11.8 12.7 Q9.5 12.1 10.4 10.7 Q11 9.9 12.1 10.8',1.25))
reg('bag','Hospital bag',features,rect(3.2,8.2,17.6,12,3.0),path('M8.1 8.2 V6.5 Q8.1 3.8 12 3.8 Q15.9 3.8 15.9 6.5 V8.2'),path(heart(12,14,.7),1.6))
reg('shopping','Shopping',features,path('M3 4.5 H5.3 L7.2 15 H18.6 L21 7.2 H6 M8.1 17.2 H18.1'),circle(9.2,20,1.15,True),circle(17,20,1.15,True),path(heart(13.5,11.1,.46),1.5))
reg('expenses','Expenses',features,path('M19.7 8 H5.8 Q3.5 8 3.5 5.7 Q3.5 3.8 5.6 3.8 H17.3 Q19.7 3.8 19.7 6.2 V18.1 Q19.7 20.3 17.5 20.3 H5.7 Q3.5 20.3 3.5 18.1 V5.8 M19.7 11.4 H15.9 Q13.5 11.4 13.5 14 Q13.5 16.5 15.9 16.5 H19.7'),circle(16.5,14,0.9,True))
reg('birthPlan','Birth plan',features,path('M6.6 3.7 H18.7 Q20 3.7 20 5 V7.8 H16.1 V18.7 Q16.1 20.3 14.5 20.3 H5.7 Q4.1 20.3 4.1 18.7 V5.5 Q4.1 3.7 6.6 3.7Z M16.1 7.8 V5.5 Q16.1 3.7 18.7 3.7 M7.6 8.2 H12.7'),path(heart(10.1,14,.64),1.55))
reg('water','Water',features,path('M12 3.2 C9.6 7 5.6 10.1 5.6 14.4 A6.4 6.4 0 0 0 18.4 14.4 C18.4 10.1 14.4 7 12 3.2Z M8.5 14.6 Q8.5 17.2 10.8 17.9',1.75))
reg('timer','Timer',features,circle(12,13.2,7.75),path('M9.5 2.9 H14.5 M12 2.9 V5.1 M17.9 7.1 L19.6 5.4 M12 8.9 V13.2 L15.1 15.3'))
reg('mood','Mood',features,circle(12,12,8.65),circle(8.5,10.1,.95,True),circle(15.5,10.1,.95,True),path('M8.3 14.2 Q12 17.5 15.7 14.2'))
reg('calendarEdit','Edit date',features,path('M3.5 9.5 H20.5 M7.5 3 V7 M16.5 3 V7 M3.5 18.7 V7.2 Q3.5 5 5.7 5 H18.3 Q20.5 5 20.5 7.2 V10 M3.5 18.7 Q3.5 20.5 5.3 20.5 H10 M12.4 20.2 L12.9 16.8 L18.6 11.1 Q19.3 10.4 20 11.1 L21 12.1 Q21.7 12.8 21 13.5 L15.3 19.2Z M17.3 12.4 L19.7 14.8',1.7))
reg('calendarCheck','Appointment',features,path(cal),path('M7.5 3 V7 M16.5 3 V7 M3.8 9.4 H20.2 M8.3 14.6 L11 17.2 L15.8 12.4',1.7))
reg('calendarNote','Calendar note',features,path(cal),path('M7.5 3 V7 M16.5 3 V7 M3.8 9.4 H20.2 M7.5 13.4 H16.5 M7.5 17 H13.5',1.65))
# Exact glyph map exported for Flutter. Active states use solid geometry.
def svg_text(inner,color=INK):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" color="{color}">{inner}</svg>'
def run(args):
    subprocess.run(args,check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
cmap={}
glyph_order=['.notdef']
glyphs={'.notdef':TTGlyphPen(None).glyph()}
for i,(name,inner) in enumerate(icons.items()):
    color=CORAL if name.endswith('Selected') else INK
    f=VECTOR/f'{name}.svg'
    f.write_text(svg_text(inner,color))
    # Color-independent geometry for the monochrome font; explicit currentColor
    # converted to fill only to prevent editor-dependent style fallback.
    tmp=WORK/f'{name}_original.svg'; tmp.write_text(svg_text(inner,INK).replace('currentColor',INK))
    outline=WORK/f'{name}.svg'
    run(['inkscape',str(tmp),'--batch-process',f'--actions=select-all;object-to-path;object-stroke-to-path;select-all;path-union;export-type:svg;export-filename:{outline};export-do'])
    pen=TTGlyphPen(None)
    # Convert outlines to quadratic TrueType paths in the 1024 UPM square.
    SVGPath(str(outline)).draw(TransformPen(Cu2QuPen(pen,max_err=.75,reverse_direction=False),(1024/24,0,0,-1024/24,0,1024)))
    g=pen.glyph()
    assert g.numberOfContours>0, name
    glyphs[name]=g; glyph_order.append(name); cmap[0xe600+i]=name
    # Raster deliverable exported directly by the vector renderer (not edited).
    run(['inkscape',str(f),'--export-type=png','--export-background-opacity=0','--export-width=192',f'--export-filename={PNG/name}.png'])
fb=FontBuilder(1024,isTTF=True)
fb.setupGlyphOrder(glyph_order); fb.setupCharacterMap(cmap); fb.setupGlyf(glyphs)
fb.setupHorizontalMetrics({n:(1024, glyphs[n].xMin if n!='.notdef' and hasattr(glyphs[n],'xMin') else 0) for n in glyph_order})
fb.setupHorizontalHeader(ascent=1024,descent=0,lineGap=0)
fb.setupNameTable({'familyName':'MamaJourneyIcons','styleName':'Regular','uniqueFontIdentifier':'MamaJourneyIcons 1.0','fullName':'Mama Journey Icons','psName':'MamaJourneyIcons-Regular','version':'Version 1.0','copyright':'Original icon geometry for Mamá Journey'})
fb.setupOS2(sTypoAscender=1024,sTypoDescender=0,sTypoLineGap=0,usWinAscent=1024,usWinDescent=0,fsSelection=0x40)
fb.setupPost();fb.setupMaxp();fb.save(str(FONT))
font=TTFont(str(FONT)); assert len(font.getBestCmap())==len(icons)
# Dart code generated from stable mapping; keeping constants permits Icon tree-shaking.
lines=["// Generated by design/line_icons/generate.py. Do not modify codepoints.","import 'package:flutter/widgets.dart';","","abstract final class MamaIcons {","  static const String fontFamily = 'MamaJourneyIcons';"]
for cp,name in cmap.items():
    rtl=', matchTextDirection: true' if name in ('back','forward','chevronLeft','chevronRight','undo') else ''
    lines.append(f'  static const IconData {name} = IconData(0x{cp:x}, fontFamily: fontFamily{rtl});')
lines+=['','  static const Map<String, IconData> all = {']+[f"    '{n}': {n}," for n in icons]+['  };','}']
(APP/'lib/mama_icons.dart').write_text('\n'.join(lines)+'\n')
meta=[{'name':n,'label':labels[n],'group':g,'codepoint':f'U+{cp:04X}','file':n+'.svg'} for g,ns in groups.items() for n in ns for cp,label in cmap.items() if label==n]
(OUT/'manifest.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2)+'\n')
# Use the same vector geometry to create a visual reference board (large readable labels).
def text(x,y,t,size=16,color=INK,weight=600,anchor='start'):
    import html
    return f'<text x="{x}" y="{y}" font-family="DejaVu Sans,sans-serif" font-size="{size}" font-weight="{weight}" fill="{color}" text-anchor="{anchor}">{html.escape(t)}</text>'
def draw_icon(name,x,y,scale,color):
    return f'<g transform="translate({x},{y}) scale({scale})" color="{color}">{icons[name]}</g>'
# Create board with category grouping, consistent padding and real active/unselected colors.
W=1200
elements=['<rect width="1200" height="100%" fill="#FCF5FF"/>',text(44,59,'Mamá Journey — Signature line icons',34,INK,800),text(44,93,'24dp grid · soft rounded strokes · original navigation pairs & interface controls',17,MUTED,400)]
y=135
for group,names in groups.items():
    elements.append(text(44,y+22,group,23,INK,700))
    y+=43
    cols=5 if group=='Navigation' else 7
    gap=12; cw=(W-88-gap*(cols-1))/cols; ch=105 if group=='Navigation' else 93
    # Navigation board: separate normal and active rows, align each functional destination.
    if group=='Navigation':
        names=names[::2]+names[1::2]
    for i,n in enumerate(names):
        xx=44+(i%cols)*(cw+gap); yy=y+(i//cols)*(ch+gap)
        elements.append(f'<rect x="{xx}" y="{yy}" width="{cw}" height="{ch}" rx="16" fill="#FFFCFF" stroke="#EADFF0"/>')
        selected=n.endswith('Selected')
        if selected: elements.append(f'<rect x="{xx+cw/2-34}" y="{yy+9}" width="68" height="52" rx="23" fill="#FCE2EF"/>')
        size=1.75 if group=='Navigation' else 1.55
        elements.append(draw_icon(n,xx+cw/2-12*size,yy+15,size,CORAL if selected else INK))
        elements.append(text(xx+cw/2,yy+ch-14,labels[n],13,MUTED if not selected else CORAL,500,'middle'))
    y+=math.ceil(len(names)/cols)*(ch+gap)+28
H=y+10
board=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'+''.join(elements).replace('height="100%"',f'height="{H}"')+'</svg>'
(OUT/'Icon_Overview.svg').write_text(board)
run(['inkscape',str(OUT/'Icon_Overview.svg'),'--export-type=png',f'--export-filename={OUT}/Icon_Overview.png','--export-width=1200'])
print(f'{len(icons)} independent glyphs; {FONT.stat().st_size:,} bytes; board {W}×{H}')
