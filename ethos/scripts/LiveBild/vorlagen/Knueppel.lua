-- LiveBild-Vorlage "Knueppel" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveBild/vorlagen/Knueppel.lua
return {
  v=1, name="Knueppel", w=198, h=100, bg={0,0,0}, img="bg.png",
  ctl={
    {name="Gas", kind="prop"},
    {name="Lenken", kind="prop"},
    {name="Blinker", kind="ta"},
  },
  el={
    {t="text", x=49, y=1, s="Gas", size=20, al="c", tw=37, c={255,147,0}, ctl=1, role="label", dyn=true, key="t1"},
    {t="circle", cx=49, cy=39, r=15, w=2, c={255,255,255}, fill={38,38,38}},
    {t="arrow", x1=75, y1=58, x2=75, y2=20, heads=2, w=2, hs=9, c={255,147,0}, ctl=1, role="track", m={"e1.png",70,20}, ms={"e2.png",70,20}, me={"e3.png",70,19}},
    {t="arrow", x1=29, y1=64, x2=69, y2=64, heads=2, w=2, hs=9, c={255,255,255}, ctl=2, role="track", m={"e4.png",29,59}, ms={"e5.png",28,59}, me={"e6.png",29,59}},
    {t="text", x=49, y=77, s="Lenken", size=20, al="c", tw=66, c={255,255,255}, ctl=2, role="label", dyn=true, key="t5"},
    {t="line", x1=97, y1=3, x2=97, y2=96, w=1, c={255,255,255}},
    {t="text", x=149, y=1, s="Blinker", size=20, al="c", tw=62, c={255,255,255}, ctl=3, role="label", dyn=true, key="t7"},
    {t="arrow", x1=107, y1=34, x2=190, y2=34, heads=2, w=2, hs=9, c={0,249,0}, ctl=3, role="track", m={"e7.png",107,29}, ms={"e8.png",106,29}, me={"e9.png",107,29}, md={"e10.png",-4.5,-4.5}},
    {t="text", x=101, y=51, s="links", size=20, al="l", tw=41, c={255,255,255}, ctl=3, role="pos", pos=-1, dyn=true, key="t9"},
    {t="text", x=196, y=77, s="rechts", size=20, al="r", tw=55, c={255,255,255}, ctl=3, role="pos", pos=1, dyn=true, key="t10"},
  },
}
