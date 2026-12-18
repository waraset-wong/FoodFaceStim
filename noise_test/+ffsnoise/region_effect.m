function [B,map]=region_effect(A,P,a,seed)
ffsnoise.noise_polygon(P);
lo=min(P); span=max(P)-lo+1;
[X,Y]=meshgrid(1:1000);
mask=inpolygon(X,Y,P(:,1),P(:,2));
dst=find(mask); x=X(dst)-lo(1); y=Y(dst)-lo(2);
map=[];
if strcmp(a.effect,'Spiral')
    if ~isfield(a,'spiralRadius') || a.spiralRadius==0
        center=lo+(span-1)/2; radius=min(span)/2;
    else
        center=[a.originX a.originY]; radius=a.spiralRadius;
    end
    u=X(dst)-center(1); v=Y(dst)-center(2);
    angle=a.strength*max(0,1-(u.^2+v.^2)/radius^2).^2;
    sx=round(center(1)+u.*cos(angle)-v.*sin(angle));
    sy=round(center(2)+u.*sin(angle)+v.*cos(angle));
    src=sub2ind(size(mask),max(1,min(1000,sy)),max(1,min(1000,sx)));
    valid=mask(src) & sx>=1 & sx<=1000 & sy>=1 & sy<=1000; src=src(valid); dst=dst(valid);
else
    m=a.main; s=a.sub; n=m*s;
    assert(m>=1 && s>=2 && n<=min(span),'Main x Sub exceeds ROI size.');
    ix=floor(x*n/span(1)); iy=floor(y*n/span(2));
    group=floor(ix/s)*m+floor(iy/s);
    tile=group*s*s+mod(ix,s)*s+mod(iy,s)+1;
    [ids,~,key]=unique(tile);
    counts=accumarray(key,1);
    stream=RandStream('mt19937ar','Seed',seed);
    % Cycle occupied tiles independently inside each main cell.
    groups=floor((ids-1)/(s*s));
    [~,order]=sort(groups+rand(stream,numel(ids),1));
    first=find([true;diff(groups(order))~=0]);
    last=[first(2:end)-1;numel(ids)];
    next=order([2:end 1]); next(last)=order(first);
    map=(1:n*n)'; map(ids(order))=ids(next);
    % Preserve unmatched pixels at polygon edges and uneven tile borders.
    common=accumarray(groups+1,counts,[m*m 1],@min);
    [k,perm]=sort(key);
    start=cumsum(counts)-counts;
    offset=(1:numel(k))'-start(k);
    keep=offset<=common(groups(k)+1);
    target=zeros(size(ids)); target(order)=next;
    src=dst(perm(start(target(k(keep)))+offset(keep)));
    dst=dst(perm(keep));
end
B=A;
for c=0:2
    B(dst+c*numel(mask))=A(src+c*numel(mask));
end
end
