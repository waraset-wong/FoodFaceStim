function [B,map] = make_noise(A,P,mode,g,r,seed,count)
%% 1. Region on the original pixel grid
assert(isa(A,'uint8') && isequal(size(A),[1000 1000 3]));
ffsnoise.noise_polygon(P);
validateattributes(seed,{'numeric'},{'integer','scalar','>=',0,'<=',2^32-1});
validateattributes(r,{'numeric'},{'integer','scalar','>=',1,'<=',300});
validateattributes(mode,{'numeric'},{'integer','scalar','>=',1,'<=',4});
if nargin<7, count=0; end
validateattributes(count,{'numeric'},{'scalar','integer','>=',0});
[X,Y]=meshgrid(1:1000);
M=inpolygon(X,Y,P(:,1),P(:,2));
s=RandStream('mt19937ar','Seed',seed);
B=A; map=[];
%% Shuffle nonempty cells. Equal areas move intact. For unequal areas,
% cycle only the common length and leave remaining pixels in place.
if mode~=1
    edges=ffsnoise.noise_edges(P,g);
    cells=cell(g,g);
    for j=1:g
        for i=1:g
            x=edges(i,1):edges(i+1,1)-1;
            y=edges(j,2):edges(j+1,2)-1;
            [v,u]=find(M(y,x));
            cells{j,i}=v(:)+y(1)-1+1000*(u(:)+x(1)-2);
        end
    end
    n=cellfun(@numel,cells);
    ids=find(n>0);
    if count==0, count=numel(ids); end
    assert(count>=2 && count<=numel(ids),'Choose 2 to %d occupied cells or 0 for all.',numel(ids));
    ids=ids(randperm(s,count));
    % Draw the tile order first in both modes to keep random choices matched.
    if mode==4
        A=applySmear(A,M,r,s);
        B=A;
    end
    [~,order]=sort(n(ids)); ids=ids(order);
    map=reshape(1:g*g,g,g);
    % Keep equal-size groups together, merging singleton groups.
    start=1;
    while start<=count
        stop=find(n(ids)==n(ids(start)),1,'last');
        if stop==start || stop==count-1, stop=stop+1; end
        if stop==count-1, stop=count; end
        group=ids(start:stop);
        common=min(n(group));
        donor=group([2:end 1]);
        map(group)=donor;
        for j=1:numel(group)
            a=cells{group(j)}; b=cells{donor(j)};
            len=common;
            for c=0:2
                B(a(1:len)+c*1e6)=A(b(1:len)+c*1e6);
            end
        end
        start=stop+1;
    end
end
%% Reversible pixel shifts along each contiguous span inside the polygon.
if mode==1 || mode==3
    B=applySmear(B,M,r,s);
end
end

function B=applySmear(B,M,r,s)
    for pass=1:2
        B=permute(B,[2 1 3]); M=M.';
        shift=round(r*interp1(linspace(1,1000,26),2*rand(s,1,26)-1,1:1000,'pchip'));
        for j=1:1000
            jumps=diff([false;M(:,j);false]);
            first=find(jumps==1); last=find(jumps==-1)-1;
            for k=1:numel(first)
                span=first(k):last(k);
                B(span,j,:)=B(circshift(span,shift(j),2),j,:);
            end
        end
    end
end
