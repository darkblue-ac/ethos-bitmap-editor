-- LiveBild-Vorlage "KnueppelSp" (Ethos Bitmap Editor)
-- Kopieren nach /scripts/LiveBild/vorlagen/KnueppelSp.lua
return {
  v=1, name="KnueppelSp", w=198, h=100, bg={0,0,0}, img="bg.png",
  ctl={
    {name="Gas", kind="prop"},
    {name="Lenken", kind="prop"},
    {name="Blinker", kind="ta"},
  },
  el={
    {t="text", x=149, y=1, s="Gas", size=20, al="c", tw=37, c={255,147,0}, ctl=1, role="label", dyn=true, key="t1"},
    {t="circle", cx=149, cy=39, r=15, w=2, c={255,255,255}, fill={38,38,38}},
    {t="arrow", x1=175, y1=58, x2=175, y2=20, heads=2, w=2, hs=9, c={255,147,0}, ctl=1, role="track", m={"e1.png",170,20}, ms={"e2.png",170,20}, me={"e3.png",170,19}},
    {t="arrow", x1=129, y1=64, x2=169, y2=64, heads=2, w=2, hs=9, c={255,255,255}, ctl=2, role="track", m={"e4.png",129,59}, ms={"e5.png",128,59}, me={"e6.png",129,59}},
    {t="text", x=149, y=77, s="Lenken", size=20, al="c", tw=66, c={255,255,255}, ctl=2, role="label", dyn=true, key="t5"},
    {t="line", x1=97, y1=3, x2=97, y2=96, w=1, c={255,255,255}},
    {t="text", x=49, y=1, s="Blinker", size=20, al="c", tw=62, c={255,255,255}, ctl=3, role="label", dyn=true, key="t7"},
    {t="arrow", x1=7, y1=34, x2=90, y2=34, heads=2, w=2, hs=9, c={0,249,0}, ctl=3, role="track", m={"e7.png",7,29}, ms={"e8.png",6,29}, me={"e9.png",7,29}, md={"e10.png",-4.5,-4.5}},
    {t="text", x=1, y=51, s="links", size=20, al="l", tw=41, c={255,255,255}, ctl=3, role="pos", pos=-1, dyn=true, key="t9"},
    {t="text", x=96, y=77, s="rechts", size=20, al="r", tw=55, c={255,255,255}, ctl=3, role="pos", pos=1, dyn=true, key="t10"},
  },
}
