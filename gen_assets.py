from PIL import Image, ImageDraw
import random, os
A = os.path.expanduser("~/workspace/games/lightning-bike/assets")
src = os.path.expanduser("~/workspace/user/media_library/image")

# character: pixelate (fine dots)
im = Image.open(f"{src}/ChatGPT_Image_2026104_21_32_03.png").convert("RGB")
im.crop((0,0,1086,1150)).resize((180,191), Image.LANCZOS).resize((720,764), Image.NEAREST).save(f"{A}/rider.png")
# bike: pixelate
b = Image.open(f"{src}/kurukaibike.webp").convert("RGB")
b.resize((111,117), Image.LANCZOS).resize((444,468), Image.NEAREST).save(f"{A}/bike.png")

# stage backgrounds: 480x270 pixel art, storm themes
def bg(name, sky, cloud, ground, accent, kind, seed):
    random.seed(seed)
    w,h=480,270
    img = Image.new("RGB", (w,h), sky); d = ImageDraw.Draw(img)
    for y in range(h):  # vertical gradient
        t=y/h; c=tuple(int(sky[i]+(cloud[i]-sky[i])*t*0.55) for i in range(3)); d.line([(0,y),(w,y)], fill=c)
    for _ in range(46):  # clouds
        x,y=random.randint(-40,w),random.randint(0,95); cw=random.randint(35,120)
        d.ellipse([x,y,x+cw,y+random.randint(10,24)], fill=cloud)
    for _ in range(130):  # rain
        x,y=random.randint(0,w),random.randint(0,h); d.line([(x,y),(x-3,y+9)], fill=accent)
    gy=h-58
    if kind=="bridge":
        d.rectangle([0,gy+26,w,h], fill=(28,44,58))  # sea
        for x in range(0,w,26): d.line([(x,gy+30),(x+14,gy+30)], fill=accent)
        d.rectangle([0,gy,w,gy+10], fill=ground)
        for x in range(30,w,130): d.line([(x,gy),(x,gy-62)], fill=ground); d.line([(x,gy-62),(x+65,gy)], fill=ground)
    elif kind=="city":
        for x in range(0,w,44):
            bh=random.randint(35,105); d.rectangle([x,gy-bh,x+36,gy], fill=ground)
            for wy in range(gy-bh+8,gy-6,13):
                for wx in range(x+6,x+30,11):
                    if random.random()<.4: d.rectangle([wx,wy,wx+5,wy+7], fill=accent)
        d.rectangle([0,gy,w,h], fill=(22,24,30))
    elif kind=="mountain":
        pts=[(0,gy)]; x=0
        while x<w: x+=random.randint(35,70); pts.append((x,gy-random.randint(25,85)))
        pts.append((w,gy)); d.polygon(pts+[(w,h),(0,h)], fill=ground)
        d.rectangle([0,gy+18,w,h], fill=(20,22,26))
    else:  # plain/coast road
        d.rectangle([0,gy,w,h], fill=ground)
        for x in range(0,w,64): d.line([(x,gy+34),(x+34,gy+34)], fill=accent)
        for x in range(10,w,95): d.line([(x,gy),(x,gy-38)], fill=(18,18,22)); d.line([(x,gy-38),(x+20,gy-30)], fill=(18,18,22))
    if random.random()<.85:  # lightning
        x=random.randint(60,w-60); pts=[(x,18)]; y=18
        while y<110: x+=random.randint(-13,13); y+=random.randint(12,24); pts.append((x,y))
        d.line(pts, fill=(240,240,200), width=2)
    img.resize((960,540), Image.NEAREST).save(f"{A}/{name}.png")

themes = {
 "bg1":((74,82,96),(48,54,66),(30,32,38),(150,170,190),"plain",1),
 "bg2":((64,78,92),(42,54,66),(36,40,46),(140,180,190),"bridge",2),
 "bg3a":((70,66,92),(46,44,64),(30,30,40),(170,160,220),"mountain",3),
 "bg3b":((60,74,84),(40,52,60),(26,30,36),(150,200,210),"city",4),
 "bg4a":((58,70,88),(38,48,62),(28,34,40),(130,170,200),"bridge",5),
 "bg4b":((76,70,80),(50,46,56),(32,30,34),(200,170,150),"plain",6),
 "bg5a":((52,62,84),(34,42,58),(24,28,36),(140,160,230),"mountain",7),
 "bg5b":((62,68,74),(42,46,52),(26,28,32),(170,190,200),"city",8),
 "bg6a":((48,56,78),(30,36,52),(22,26,34),(130,150,220),"bridge",9),
 "bg6b":((68,60,72),(44,40,50),(28,26,32),(210,180,170),"mountain",10),
 "bg7":((42,48,70),(26,30,46),(18,20,28),(150,170,255),"city",11),
 "bg8":((30,34,52),(18,20,34),(12,14,20),(255,220,130),"plain",12),
}
for n,(s,c,g,a,k,seed) in themes.items(): bg(n,s,c,g,a,k,seed)
print("assets:", sorted(os.listdir(A)))
