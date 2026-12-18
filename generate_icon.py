"""
Roommate Finder — Final Icon
Key insight: draw chimney as part of the right WALL (connected at top-right corner),
not as a separate floating element. The chimney rises from the right wall top-corner.
This matches the reference image exactly.
"""
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

SIZE = 1024
OUT  = r"e:\my_work\roommate_finder\assets\icons\appicon.png"
GOLD  = (203, 163,  92)
GOLDB = (240, 210, 130)
GOLDD = (150, 108,  30)
BG    = ( 13,  13,  13)

img  = Image.new("RGB", (SIZE, SIZE), BG)
draw = ImageDraw.Draw(img)

def seg(x0,y0,x1,y1,w,c=None):
    c=c or GOLD
    dx,dy=x1-x0,y1-y0; L=math.hypot(dx,dy)
    if L<1: return
    px,py=-dy/L*(w/2),dx/L*(w/2)
    draw.polygon([(x0+px,y0+py),(x1+px,y1+py),(x1-px,y1-py),(x0-px,y0-py)],fill=c)
    r=int(w/2)
    draw.ellipse([x0-r,y0-r,x0+r,y0+r],fill=c)
    draw.ellipse([x1-r,y1-r,x1+r,y1+r],fill=c)

def pline(pts,w,c=None):
    for i in range(len(pts)-1):
        seg(pts[i][0],pts[i][1],pts[i+1][0],pts[i+1][1],w,c or GOLD)

def ring(cx,cy,r,w,c=None,steps=100):
    c=c or GOLD
    pts=[(cx+r*math.cos(2*math.pi*i/steps),cy+r*math.sin(2*math.pi*i/steps))
         for i in range(steps+1)]
    pline(pts,w,c)

def arc(cx,cy,rx,ry,a0,a1,steps=80):
    return [(cx+rx*math.cos(math.radians(a)),cy+ry*math.sin(math.radians(a)))
            for a in [a0+(a1-a0)*i/steps for i in range(steps+1)]]

def qbez(x0,y0,cx,cy,x1,y1,steps=90):
    pts=[]
    for i in range(steps+1):
        t=i/steps
        pts.append(((1-t)**2*x0+2*(1-t)*t*cx+t**2*x1,
                    (1-t)**2*y0+2*(1-t)*t*cy+t**2*y1))
    return pts

# background
R=200
draw.rectangle([R,0,SIZE-R,SIZE],fill=BG); draw.rectangle([0,R,SIZE,SIZE-R],fill=BG)
for cx,cy in [(R,R),(SIZE-R,R),(R,SIZE-R),(SIZE-R,SIZE-R)]:
    draw.ellipse([cx-R,cy-R,cx+R,cy+R],fill=BG)

SW=36; SP=32

# ══════════════════════════════════════════════════════
# HOUSE — chimney connected to right roof slope
# Reference: chimney sits ON the right slope, its left
# wall aligns with right wall of house. Roof right slope
# runs INTO the chimney left wall (T-junction).
# ══════════════════════════════════════════════════════

# Peak and wall coords
PKX,PKY = 512,112
WL,WR   = 215,809
WBY,WTY = 790,418    # wall bottom y, wall top y (= roof end y)

# Roof ends
LRX,LRY = 148,WTY
RRX,RRY = WR, WTY    # right roof end = right wall top

# Chimney: attached to right wall, rises upward
# Left wall of chimney = right wall of house (WR)
# Chimney width = 66px to the right → x: WR..WR+66
# Chimney top = 148,  Chimney bottom = WTY (connects at wall-top / roof-end)
CH_L = WR          # chimney left  = right wall
CH_R = WR + 66     # chimney right
CH_TOP = 148       # chimney top y
CH_BOT = WTY       # chimney bottom y = roof end y

# Draw order: roof first, then chimney walls over it

# ── ROOF ──────────────────────────────────────────────────────────────────────
# Extend right slope all the way to chimney RIGHT edge so it fills the base
pline([(LRX,LRY),(PKX,PKY),(CH_R, PKY + (CH_R-PKX)/(CH_R-PKX+1)*(WTY-PKY))], SW)
# simpler: just go to a point past chimney
RRX2 = CH_R
RRY2 = int(PKY + (RRX2-PKX)/(WR-PKX)*(WTY-PKY))
pline([(LRX,LRY),(PKX,PKY),(RRX2, RRY2)], SW)

# ── CHIMNEY ───────────────────────────────────────────────────────────────────
seg(CH_L, CH_TOP, CH_R, CH_TOP, SW)   # top cap
seg(CH_R, CH_TOP, CH_R, CH_BOT, SW)   # right wall
seg(CH_L, CH_TOP, CH_L, CH_BOT, SW)   # left wall

# ── WALLS ─────────────────────────────────────────────────────────────────────
seg(WL,  WTY, WL,  WBY, SW)   # left wall
seg(WR,  WTY, WR,  WBY, SW)   # right wall (also = chimney left wall below roof)
seg(WL,  WBY, WR,  WBY, SW)   # floor

# ── PEOPLE ────────────────────────────────────────────────────────────────────
LCX,RCX = 355,648
HY,HR   = 480,46
SHW,SHY = 78,546
LGT     = 636

for cx in [LCX,RCX]:
    ring(cx,HY,HR,SP,GOLDB)
    seg(cx-SHW,WBY,cx-SHW,LGT,SP)
    seg(cx+SHW,LGT,cx+SHW,WBY,SP)
    pline(qbez(cx-SHW,LGT,cx,SHY,cx+SHW,LGT),SP)

# ── DOOR ──────────────────────────────────────────────────────────────────────
DL,DR=480,544
seg(DL,WBY,DL,718,20,GOLDD); seg(DR,718,DR,WBY,20,GOLDD)
pline(arc(512,718,32,32,180,360),20,GOLDD)

# ── TEXT ──────────────────────────────────────────────────────────────────────
fb=fs=None
for fp in [r"C:\Windows\Fonts\georgiab.ttf",r"C:\Windows\Fonts\Georgia.ttf",
           r"C:\Windows\Fonts\timesbd.ttf",r"C:\Windows\Fonts\arialbd.ttf"]:
    if os.path.exists(fp):
        fb=ImageFont.truetype(fp,66); fs=ImageFont.truetype(fp,36); break
if fb:
    for txt,f,y,col in [("ROOMMATE",fb,822,GOLD),("F I N D E R",fs,898,GOLDD)]:
        bb=draw.textbbox((0,0),txt,font=f)
        draw.text(((SIZE-(bb[2]-bb[0]))//2,y),txt,font=f,fill=col)

# ── BORDER ────────────────────────────────────────────────────────────────────
BW,BO=4,20
draw.rectangle([BO,BO,SIZE-BO,BO+BW],fill=GOLD)
draw.rectangle([BO,SIZE-BO-BW,SIZE-BO,SIZE-BO],fill=GOLD)
draw.rectangle([BO,BO,BO+BW,SIZE-BO],fill=GOLD)
draw.rectangle([SIZE-BO-BW,BO,SIZE-BO,SIZE-BO],fill=GOLD)

glow=img.filter(ImageFilter.GaussianBlur(2))
img=Image.blend(img,glow,0.12)
img.save(OUT,"PNG"); print("✅  Saved:", OUT)
