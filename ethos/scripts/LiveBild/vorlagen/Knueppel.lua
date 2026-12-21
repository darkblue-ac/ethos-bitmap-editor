-- LiveBild-Vorlage "Knueppel" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveBild/vorlagen/Knueppel.lua
return {
  v=1, name="Knueppel", w=198, h=100, bg={0,0,0}, img="bg.png",
  ctl={
    {name="Knüppel hoch/runter", kind="prop", src="GasL"},
    {name="Knüppel links/rechts", kind="prop", src="LenkenL"},
    {name="Taster", kind="ta", src="VarT5"},
  },
  el={
    {t="text", x=49, y=1, s="", size=20, al="c", tw=37, c={255,147,0}, ctl=1, role="label", dyn=true, key="t1"},
    {t="circle", cx=49, cy=39, r=15, w=2, c={255,255,255}, fill={38,38,38}},
    {t="arrow", x1=75, y1=58, x2=75, y2=20, heads=0, w=2, hs=8, c={255,147,0}, ctl=1, role="track", m={"e1.png",74,19}},
    {t="arrow", x1=29, y1=64, x2=69, y2=64, heads=0, w=2, hs=8, c={255,255,255}, ctl=2, role="track", m={"e2.png",28,63}},
    {t="text", x=49, y=77, s="", size=20, al="c", tw=66, c={255,255,255}, ctl=2, role="label", dyn=true, key="t5"},
    {t="line", x1=97, y1=3, x2=97, y2=96, w=1, c={255,255,255}},
    {t="text", x=149, y=1, s="", size=20, al="c", tw=62, c={160,160,160}, ctl=3, role="label", dyn=true, key="t7"},
    {t="line", x1=107, y1=34, x2=190, y2=34, w=2, c={0,249,0}, ctl=3, role="track", m={"e3.png",106,33}, md={"e4.png",-4.5,-4.5}},
    {t="text", x=101, y=51, s="", size=20, al="l", tw=41, c={255,255,255}, ctl=3, role="pos", pos=-1, dyn=true, key="t9"},
    {t="text", x=196, y=77, s="", size=20, al="r", tw=55, c={255,255,255}, ctl=3, role="pos", pos=1, dyn=true, key="t10"},
  },
}
