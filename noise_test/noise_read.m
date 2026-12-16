function A=noise_read(source)
try
    [im,pal,alpha]=imread(source);
catch err
    tmp=[tempname '.png'];
    clean=onCleanup(@()removeTemp(tmp));
    script=fullfile(fileparts(mfilename('fullpath')),'noise_decode.py');
    % Pass paths through the environment so filenames are never shell code.
    old=getenv('NOISE_SOURCE'); out=getenv('NOISE_OUT'); code=getenv('NOISE_SCRIPT');
    restore=onCleanup(@()restoreEnv(old,out,code));
    setenv('NOISE_SOURCE',source); setenv('NOISE_OUT',tmp); setenv('NOISE_SCRIPT',script);
    if ispc, cmd='python "%NOISE_SCRIPT%"'; else, cmd='python3 "$NOISE_SCRIPT"'; end
    [status,msg]=system(cmd);
    if status~=0, error('%s. Python/Pillow fallback failed: %s',err.message,msg); end
    [im,pal,alpha]=imread(tmp);
end
if ~isempty(pal)
    ix=double(im); if isinteger(im), ix=ix+1; end
    im=reshape(pal(ix(:),:),size(im,1),size(im,2),3);
end
im=unit(im);
if size(im,3)==1, im=repmat(im,1,1,3); end
assert(size(im,3)==3,'Convert to RGB before importing.');
if ~isempty(alpha)
    a=unit(alpha); im=im.*a+(128/255)*(1-a);
end
h=size(im,1); w=size(im,2);
sz=max(1,round([h w]*(1000/max(h,w))));
if ~isequal(sz,[h w])
    if exist('imresize','file') && license('test','image_toolbox')
        im=imresize(im,sz,'bicubic','Antialiasing',true);
    else
        im=resizeAxis(resizeAxis(im,sz(1)),sz(2));
    end
end
A=repmat(uint8(128),1000,1000,3);
pad=floor((1000-sz)/2);
A(pad(1)+(1:sz(1)),pad(2)+(1:sz(2)),:)=uint8(255*im);
end
function y=unit(x)
y=double(x);
if isinteger(x), y=y/double(intmax(class(x))); end
end
function y=resizeAxis(x,m)
n=size(x,1);
if n>m
    edges=linspace(0,n,m+1);
    sums=cumsum(cat(1,zeros(1,size(x,2),3),x),1);
    x=diff(interp1(0:n,sums,edges(:)),1,1)*(m/n);
elseif n==1
    x=repmat(x,m,1,1);
elseif n<m
    x=interp1(1:n,x,max(1,min(n,((1:m)'-.5)*n/m+.5)),'pchip');
end
y=permute(x,[2 1 3]);
end
function removeTemp(tmp)
if isfile(tmp), delete(tmp); end
end
function restoreEnv(a,b,c)
setenv('NOISE_SOURCE',a); setenv('NOISE_OUT',b); setenv('NOISE_SCRIPT',c);
end
