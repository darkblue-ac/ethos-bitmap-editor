-- LiveLabels-Vorlage "KnueppelSp" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveLabels/vorlagen/KnueppelSp.lua
return {
  v=1, name="KnueppelSp", w=198, h=100, bg={0,0,0}, img="bg.png",
  ctl={
    {name="Knüppel hoch/runter", kind="prop", src="GasR"},
    {name="Knüppel links/rechts", kind="prop", src="LenkenR"},
    {name="Taster", kind="ta", src="VarT6"},
  },
  el={
    {t="text", x=149, y=1, s="", size=20, al="c", bold=true, tw=38, mw=95, c={255,147,0}, ctl=1, role="label", dyn=true, key="t1"},
    {t="circle", cx=149, cy=44, r=15, w=2, c={255,255,255}, fill={38,38,38}},
    {t="arrow", x1=175, y1=63, x2=175, y2=25, heads=0, w=2, hs=8, c={255,147,0}, ctl=1, role="track", m={"e1.png",174,24}},
    {t="arrow", x1=129, y1=69, x2=169, y2=69, heads=0, w=2, hs=8, c={255,255,255}, ctl=2, role="track", m={"e2.png",128,68}},
    {t="text", x=149, y=77, s="", size=20, al="c", bold=true, tw=71, mw=95, c={255,255,255}, ctl=2, role="label", dyn=true, key="t5", va="b"},
    {t="line", x1=97, y1=3, x2=97, y2=96, w=1, c={255,255,255}},
    {t="text", x=49, y=1, s="", size=20, al="c", bold=true, tw=68, mw=92, c={255,255,255}, ctl=3, role="label", dyn=true, key="t7"},
    {t="line", x1=7, y1=34, x2=90, y2=34, w=2, c={0,249,0}, ctl=3, role="track", m={"e3.png",6,33}, md={"e4.png",-4.5,-4.5}},
    {t="text", x=1, y=51, s="", size=20, al="l", bold=true, tw=46, mw=92, c={255,255,255}, ctl=3, role="pos", pos=-1, dyn=true, key="t9", fg="b1"},
    {t="text", x=96, y=77, s="", size=20, al="r", bold=true, tw=61, mw=92, c={255,255,255}, ctl=3, role="pos", pos=1, dyn=true, key="t10", fg="b1"},
  },
}
