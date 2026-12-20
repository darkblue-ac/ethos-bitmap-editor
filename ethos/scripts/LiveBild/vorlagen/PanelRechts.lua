-- LiveBild-Vorlage "PanelRechts" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveBild/vorlagen/PanelRechts.lua
return {
  v=1, name="PanelRechts", w=100, h=228, bg={0,0,0}, img="bg.png",
  ctl={
    {name="Licht", kind="sw"},
    {name="Hupe", kind="ta"},
    {name="Getriebe", kind="sw"},
    {name="Lautstärke", kind="prop"},
  },
  el={
    {t="arrow", x1=89, y1=6, x2=89, y2=50, heads=2, w=2, hs=9, c={255,255,255}, ctl=1, role="track", m={"e1.png",84,6}, ms={"e2.png",84,5}, me={"e3.png",84,6}, md={"e4.png",-4.5,-4.5}},
    {t="text", x=80, y=2, s="an", size=16, al="r", tw=18, c={255,255,255}, ctl=1, role="pos", pos=-1, dyn=true, key="t2"},
    {t="text", x=6, y=19, s="Licht", size=16, al="l", tw=34, c={255,255,255}, ctl=1, role="label", dyn=true, key="t3"},
    {t="text", x=80, y=36, s="aus", size=16, al="r", tw=26, c={255,255,255}, ctl=1, role="pos", pos=1, dyn=true, key="t4"},
    {t="line", x1=4, y1=56, x2=96, y2=56, w=1, c={70,70,70}},
    {t="circle", cx=78, cy=77, r=12, w=2, c={0,249,0}, ctl=2, role="sym", m={"e5.png",65,64}},
    {t="circle", cx=78, cy=77, r=5, w=1, c={0,249,0}, fill={0,249,0}, ctl=2, role="press", mf={"e6.png",72,71}, m={"e7.png",72,71}},
    {t="text", x=6, y=69, s="Hupe", size=16, al="l", tw=39, c={255,255,255}, ctl=2, role="label", dyn=true, key="t8"},
    {t="line", x1=4, y1=97, x2=96, y2=97, w=1, c={70,70,70}},
    {t="arrow", x1=89, y1=104, x2=89, y2=148, heads=2, w=2, hs=9, c={255,255,255}, ctl=3, role="track", m={"e8.png",84,104}, ms={"e9.png",84,103}, me={"e10.png",84,104}, md={"e11.png",-4.5,-4.5}},
    {t="text", x=80, y=100, s="1. Gang", size=16, al="r", tw=57, c={255,255,255}, ctl=3, role="pos", pos=-1, dyn=true, key="t11"},
    {t="text", x=80, y=117, s="2. Gang", size=16, al="r", tw=57, c={255,255,255}, ctl=3, role="pos", pos=0, dyn=true, key="t12"},
    {t="text", x=80, y=134, s="3. Gang", size=16, al="r", tw=57, c={255,255,255}, ctl=3, role="pos", pos=1, dyn=true, key="t13"},
    {t="line", x1=4, y1=156, x2=96, y2=156, w=1, c={70,70,70}},
    {t="text", x=50, y=167, s="Lautstärke", size=15, al="c", tw=71, c={255,147,0}, ctl=4, role="label", dyn=true, key="t15"},
    {t="arrow", x1=8, y1=193, x2=92, y2=193, heads=2, w=2, hs=9, c={255,147,0}, ctl=4, role="track", m={"e12.png",8,188}, ms={"e13.png",7,188}, me={"e14.png",8,188}},
    {t="text", x=5, y=204, s="leise", size=13, al="l", tw=27, c={255,147,0}, ctl=4, role="pos", pos=-1, dyn=true, key="t17"},
    {t="text", x=95, y=204, s="laut", size=13, al="r", tw=21, c={255,147,0}, ctl=4, role="pos", pos=1, dyn=true, key="t18"},
  },
}
