function noise_polygon(P)
assert(size(P,2)==2 && size(P,1)>=3 && all(P(:)>=1 & P(:)<=1000 & P(:)==round(P(:))),'Choose at least 3 points in 1..1000.');
assert(size(unique(P,'rows'),1)==size(P,1),'Repeated point. The outline closes automatically.');
p=polyshape(P(:,1),P(:,2),'Simplify',false);
assert(issimplified(p) && area(p)>0,'Follow the outline clockwise or counterclockwise without crossings.');
end
