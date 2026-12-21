-- LiveBild-Vorlage "PanelRechts" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveBild/vorlagen/PanelRechts.lua
return {
  v=1, name="PanelRechts", w=100, h=228, bg={0,0,0}, img="bg.png",
  ctl={
    {name="Schalter oben", kind="sw", src="SD"},
    {name="Taster", kind="ta", src="SF"},
    {name="Schalter unten", kind="sw", src="SB"},
    {name="Drehgeber", kind="prop", src="L2|DrehgebR"},
  },
  el={
    {t="line", x1=89, y1=6, x2=89, y2=50, w=2, c={255,255,255}, ctl=1, role="track", m={"e1.png",88,5}, md={"e2.png",-4.5,-4.5}},
    {t="text", x=80, y=2, s="", size=16, al="r", tw=18, c={255,255,255}, ctl=1, role="pos", pos=-1, ac={255,255,255}, dyn=true, key="t2"},
    {t="text", x=6, y=19, s="", size=16, al="l", tw=34, c={160,160,160}, ctl=1, role="label", dyn=true, key="t3"},
    {t="text", x=80, y=36, s="", size=16, al="r", tw=26, c={255,255,255}, ctl=1, role="pos", pos=1, ac={255,255,255}, dyn=true, key="t4"},
    {t="line", x1=4, y1=56, x2=96, y2=56, w=1, c={70,70,70}},
    {t="circle", cx=78, cy=77, r=12, w=2, c={0,249,0}, ctl=2, role="sym", m={"e3.png",65,64}},
    {t="circle", cx=78, cy=77, r=5, w=1, c={0,249,0}, fill={0,249,0}, ctl=2, role="press", mf={"e4.png",72,71}, m={"e5.png",72,71}},
    {t="text", x=6, y=69, s="", size=16, al="l", tw=39, c={255,255,255}, ctl=2, role="label", dyn=true, key="t8"},
    {t="line", x1=4, y1=97, x2=96, y2=97, w=1, c={70,70,70}},
    {t="line", x1=89, y1=104, x2=89, y2=148, w=2, c={255,255,255}, ctl=3, role="track", m={"e6.png",88,103}, md={"e7.png",-4.5,-4.5}},
    {t="text", x=80, y=100, s="", size=16, al="r", tw=57, c={255,255,255}, ctl=3, role="pos", pos=-1, ac={255,255,255}, dyn=true, key="t11"},
    {t="text", x=80, y=117, s="", size=16, al="r", tw=57, c={255,255,255}, ctl=3, role="pos", pos=0, ac={255,255,255}, dyn=true, key="t12"},
    {t="text", x=80, y=134, s="", size=16, al="r", tw=57, c={255,255,255}, ctl=3, role="pos", pos=1, ac={255,255,255}, dyn=true, key="t13"},
    {t="line", x1=4, y1=156, x2=96, y2=156, w=1, c={70,70,70}},
    {t="text", x=50, y=167, s="", size=15, al="c", tw=71, c={255,147,0}, ctl=4, role="label", dyn=true, key="t15"},
    {t="arrow", x1=8, y1=193, x2=92, y2=193, heads=0, w=2, hs=8, c={255,147,0}, ctl=4, role="track", m={"e8.png",7,192}},
    {t="text", x=5, y=204, s="", size=13, al="l", tw=27, c={255,147,0}, ctl=4, role="pos", pos=-1, dyn=true, key="t17"},
    {t="text", x=95, y=204, s="", size=13, al="r", tw=21, c={255,147,0}, ctl=4, role="pos", pos=1, dyn=true, key="t18"},
  },
}
