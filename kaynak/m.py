import sys
from PIL import Image
n=sys.argv[1].split(',');k=int(sys.argv[2]) if len(sys.argv)>2 else 2
a=[Image.open(f'cikti/{i}.jpg') for i in n];w,h=a[0].size;s=(960/w) if k==2 else 1
w2=int(w*s*(1 if k==1 else 1));h2=int(h*w2/w)
c=Image.new('RGB',(w2*k,h2*((len(a)+k-1)//k)))
for i,x in enumerate(a):c.paste(x.resize((w2,h2)) if x.size!=(w2,h2) else x,((i%k)*w2,(i//k)*h2))
c.save('cikti/m.jpg',quality=86)
