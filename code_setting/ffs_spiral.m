function out=ffs_spiral(im,seed)
% Full-frame equivalent of noise_test/+ffsnoise/region_effect, defaults
% Spiral then MainSub. Cache the spiral and shuffle intact 20 px tiles
% within each 100 px cell. Works on RGB and grayscale.
assert(size(im,1)==1000 && size(im,2)==1000);
persistent src
if isempty(src)
    [u,v]=meshgrid((1:1000)-500.5);
    angle=13*max(0,1-(u.^2+v.^2)/500^2).^2;
    x=round(500.5+u.*cos(angle)-v.*sin(angle));
    y=round(500.5+u.*sin(angle)+v.*cos(angle));
    src=sub2ind([1000 1000],y,x);
end
stream=RandStream('mt19937ar','Seed',seed);
[~,order]=sort(rand(stream,25,100),1);
order=order+25*(0:99);
map=zeros(2500,1);
map(order(:))=reshape(order([2:end 1],:),[],1);
% Dimensions: pixel y,x, sub y,x, main y,x, channel
dims=[20 5 10 20 5 10 size(im,3)];
a=reshape(im,[],size(im,3));
a=permute(reshape(a(src(:),:),dims),[1 4 2 5 3 6 7]);
a=reshape(a,400,2500,[]);
out=ipermute(reshape(a(:,map,:),dims([1 4 2 5 3 6 7])),[1 4 2 5 3 6 7]);
out=reshape(out,size(im));
end
