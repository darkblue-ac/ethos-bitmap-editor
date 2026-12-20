-- LiveBild-Vorlage "PanelRechts" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveBild/vorlagen/PanelRechts.lua
return {
  v=1, name="PanelRechts", w=100, h=228, bg={0,0,0},
  ctl={
    {name="Licht", kind="sw"},
    {name="Hupe", kind="ta"},
    {name="Getriebe", kind="sw"},
    {name="Lautstärke", kind="prop"},
  },
  el={
    {t="arrow", x1=89, y1=3, x2=89, y2=53, heads=2, w=2, c={255,255,255}, ctl=1, role="track"},
    {t="text", x=80, y=2, s="an", size=16, al="r", c={255,255,255}, ctl=1, role="pos", pos=-1, dyn=true, key="t2"},
    {t="text", x=6, y=19, s="Licht", size=16, al="l", c={255,255,255}, ctl=1, role="label", dyn=true, key="t3"},
    {t="text", x=80, y=36, s="aus", size=16, al="r", c={255,255,255}, ctl=1, role="pos", pos=1, dyn=true, key="t4"},
    {t="line", x1=4, y1=56, x2=96, y2=56, w=1, c={70,70,70}},
    {t="circle", cx=78, cy=77, r=12, w=2, c={0,249,0}, ctl=2, role="sym"},
    {t="circle", cx=78, cy=77, r=5, w=1, c={0,249,0}, fill={0,249,0}, ctl=2, role="press"},
    {t="text", x=6, y=69, s="Hupe", size=16, al="l", c={255,255,255}, ctl=2, role="label", dyn=true, key="t8"},
    {t="line", x1=4, y1=97, x2=96, y2=97, w=1, c={70,70,70}},
    {t="arrow", x1=89, y1=101, x2=89, y2=151, heads=2, w=2, c={255,255,255}, ctl=3, role="track"},
    {t="text", x=80, y=100, s="1. Gang", size=16, al="r", c={255,255,255}, ctl=3, role="pos", pos=-1, dyn=true, key="t11"},
    {t="text", x=80, y=117, s="2. Gang", size=16, al="r", c={255,255,255}, ctl=3, role="pos", pos=0, dyn=true, key="t12"},
    {t="text", x=80, y=134, s="3. Gang", size=16, al="r", c={255,255,255}, ctl=3, role="pos", pos=1, dyn=true, key="t13"},
    {t="line", x1=4, y1=156, x2=96, y2=156, w=1, c={70,70,70}},
    {t="text", x=50, y=167, s="Lautstärke", size=15, al="c", c={255,147,0}, ctl=4, role="label", dyn=true, key="t15"},
    {t="arrow", x1=8, y1=193, x2=92, y2=193, heads=2, w=2, c={255,147,0}, ctl=4, role="track"},
    {t="text", x=5, y=204, s="leise", size=13, al="l", c={255,147,0}, ctl=4, role="pos", pos=-1, dyn=true, key="t17"},
    {t="text", x=95, y=204, s="laut", size=13, al="r", c={255,147,0}, ctl=4, role="pos", pos=1, dyn=true, key="t18"},
  },
}
