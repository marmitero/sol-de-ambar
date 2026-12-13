import numpy as np
from PIL import Image
def texture(name):
 return np.asarray(Image.open('game/'+name+'.jpg').convert('RGB'),np.float32)/255.
a,b,c=map(texture,('earth','sparse_grass_diff','grass_path_2_diff'))
def smooth(lo,hi,v):
 q=np.clip((v-lo)/(hi-lo),0,1)
 return q*q*(3-2*q)
def sample(tex,u,v):
 return tex[((v%1)*len(tex)).astype(int),((u%1)*tex.shape[1]).astype(int)]
out=np.empty((2304,2624,3),np.uint8)
x=(np.arange(2624,dtype=np.float32)+.5)/16-65
for k in range(0,2304,64):
 z=((np.arange(k,k+64,dtype=np.float32)+.5)/16-73.5)[:,None]
 dist=200
 for route in [[(0,35),(-23,14),(22,1),(-17,-20),(0,-43)],[(4,39),(44,34),(64,18),(54,4),(60,-23)]]:
  for (i,j),(m,n) in zip(route,route[1:]):
   dx,dz=m-i,n-j
   t=np.clip(((x-i)*dx+(z-j)*dz)/(dx*dx+dz*dz),0,1)
   dist=np.minimum(dist,np.hypot(x-i-dx*t,z-j-dz*t))
 w=np.sin(x*.34+z*.18)*.48+np.cos(z*.51-x*.14)*.32+np.sin(x*1.4+z)*.12
 g=smooth(-.55,.75,w)[...,None]
 v=sample(b,x/4.1+.04*w,z/4.1+.04*w)
 road=1-smooth(.64,1.72,dist+w*.32+v[:,:,1]*.48)
 base=sample(a,x/6.4,z/6.4)*(1-g)+v*g
 l=base@np.array([.26,.63,.11])
 base=(base*.69+l[...,None]*.31)*[.87,1.1,1.04]
 soil=sample(c,x/3.4,z/3.4)*[.95,.97,1.]
 out[k:k+64]=np.clip((base+(soil-base)*road[...,None])*[286,306,295],0,255)
Image.fromarray(out).save('floor.png')
