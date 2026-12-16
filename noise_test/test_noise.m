function test_noise
[X,Y]=meshgrid(1:1000);
A=uint8(cat(3,mod(X,256),mod(Y,256),mod(X+Y,256)));
P=[201 201;600 201;600 600;201 600];
for m=1:4
    Q=P;
    if m==3, Q(1,1)=240; end
    mask=inpolygon(X,Y,Q(:,1),Q(:,2));
    B=make_noise(A,Q,m,10,50,42);
    assert(isequal(B,make_noise(A,Q,m,10,50,42)));
    delta=any(B~=A,3);
    assert(~any(delta(~mask)) && any(delta(mask)));
    if m==2, assert(isequal(sort(B(:)),sort(A(:)))); end
end
for n=[4 8 10]
    t=(0:n-1)'*2*pi/n;
    rad=300+90*mod((1:n)',2);
    Q=round(500+rad.*[cos(t) sin(t)]);
    mask=inpolygon(X,Y,Q(:,1),Q(:,2));
    for m=1:4
        [B,map]=make_noise(A,Q,m,10,60,42,7);
        if m~=1, assert(nnz(map(:)~=(1:100)')==7); end
        delta=any(B~=A,3);
        assert(~any(delta(~mask)) && any(delta(mask)));
        assert(isequal(sortrows(reshape(A,[],3)),sortrows(reshape(B,[],3))));
    end
end
[firstGrid,mapG]=make_noise(A,P,3,10,60,42,12);
[firstSmear,mapS]=make_noise(A,P,4,10,60,42,12);
assert(isequal(mapG,mapS) && ~isequal(firstGrid,firstSmear));
tmp=[tempname '.png'];
cleanup=onCleanup(@()delete(tmp));
for sz={[300 600],[1200 600],[1000 1000],[1 20]}
    imwrite(zeros(sz{1},'uint8'),tmp);
    out=noise_read(tmp);
    assert(isequal(size(out),[1000 1000 3]) && out(500,500,1)==0);
    if sz{1}(1)~=sz{1}(2), assert(out(1,1,1)==128); end
end
y=noise_color(A,true);
assert(isequal(y(:,:,1),y(:,:,2),y(:,:,3)) && isequal(noise_color(A,false),A));
logPath=[tempname '.json'];
noise_write(logPath,struct('outline_xy',Q,'grayscale_both',true,'main_rotation_deg',180));
cfg=jsondecode(fileread(logPath)); delete(logPath);
assert(isequal(cfg.outline_xy,Q) && cfg.grayscale_both && cfg.main_rotation_deg==180);
disp('Noise checks passed');
end
