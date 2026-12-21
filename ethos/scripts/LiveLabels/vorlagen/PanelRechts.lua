-- LiveLabels-Vorlage "PanelRechts" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveLabels/vorlagen/PanelRechts.lua
return {
  v=1, name="PanelRechts", w=100, h=228, bg={0,0,0}, img="bg.png",
  ctl={
    {name="Schalter oben", kind="sw", src="SD"},
    {name="Taster", kind="ta", src="SF"},
    {name="Drehgeber", kind="prop", src="L2|DrehgebR"},
    {name="Schalter unten", kind="sw", src="SB"},
  },
  el={
    {t="line", x1=89, y1=6, x2=89, y2=50, w=2, c={255,255,255}, ctl=1, role="track", m={"e1.png",88,5}, md={"e2.png",-4.5,-4.5}},
    {t="text", x=80, y=2, s="", size=16, al="r", bold=true, tw=19, mw=76, c={255,255,255}, ctl=1, role="pos", pos=-1, ac={255,255,255}, dyn=true, key="t2", fg="p1"},
    {t="text", x=6, y=19, s="", size=16, al="l", bold=true, tw=39, mw=74, c={255,255,255}, ctl=1, role="label", dyn=true, key="t3"},
    {t="text", x=80, y=36, s="", size=16, al="r", bold=true, tw=28, mw=76, c={255,255,255}, ctl=1, role="pos", pos=1, ac={255,255,255}, dyn=true, key="t4", fg="p1"},
    {t="line", x1=4, y1=56, x2=96, y2=56, w=1, c={255,255,255}},
    {t="circle", cx=78, cy=77, r=12, w=2, c={0,249,0}, ctl=2, role="sym", m={"e3.png",65,64}},
    {t="circle", cx=78, cy=77, r=5, w=1, c={0,249,0}, fill={0,249,0}, ctl=2, role="press", mf={"e4.png",72,71}, m={"e5.png",72,71}},
    {t="text", x=6, y=69, s="", size=16, al="l", bold=true, tw=40, mw=58, c={255,255,255}, ctl=2, role="label", dyn=true, key="t8"},
    {t="line", x1=4, y1=97, x2=96, y2=97, w=1, c={255,255,255}},
    {t="text", x=50, y=109, s="", size=15, al="c", bold=true, tw=76, mw=92, c={255,147,0}, ctl=3, role="label", dyn=true, key="t10"},
    {t="arrow", x1=8, y1=136, x2=92, y2=136, heads=0, w=2, hs=8, c={255,147,0}, ctl=3, role="track", m={"e6.png",7,135}},
    {t="text", x=5, y=147, s="", size=13, al="l", bold=true, tw=29, mw=44, c={255,147,0}, ctl=3, role="pos", pos=-1, dyn=true, key="t12", fg="p3"},
    {t="text", x=95, y=147, s="", size=13, al="r", bold=true, tw=24, mw=44, c={255,147,0}, ctl=3, role="pos", pos=1, dyn=true, key="t13", fg="p3"},
    {t="line", x1=4, y1=165, x2=96, y2=165, w=1, c={255,255,255}},
    {t="line", x1=89, y1=172, x2=89, y2=216, w=2, c={255,255,255}, ctl=4, role="track", m={"e7.png",88,171}, md={"e8.png",-4.5,-4.5}},
    {t="text", x=80, y=168, s="", size=16, al="r", bold=true, tw=59, mw=76, c={255,255,255}, ctl=4, role="pos", pos=-1, ac={255,255,255}, dyn=true, key="t16", fg="p4"},
    {t="text", x=80, y=185, s="", size=16, al="r", bold=true, tw=59, mw=76, c={255,255,255}, ctl=4, role="pos", pos=0, ac={255,255,255}, dyn=true, key="t17", fg="p4"},
    {t="text", x=80, y=202, s="", size=16, al="r", bold=true, tw=59, mw=76, c={255,255,255}, ctl=4, role="pos", pos=1, ac={255,255,255}, dyn=true, key="t18", fg="p4"},
    {t="line", x1=4, y1=227, x2=96, y2=227, w=1, c={255,255,255}},
  },
}
