function [sz,e,swap,inverted,gray,id,shown]=noise_screen(A,B,sz,e,swap,inverted,gray)
%% Psychtoolbox preview only, return final settings on Esc
shown=false;
KbName('UnifyKeyNames');
id=max(Screen('Screens'));
[W,H]=Screen('WindowSize',id);
d=inputdlg({'Image size px','Eccentricity px (center to center)','Screen ID'},...
    sprintf('Preview %d x %d',W,H),1,{num2str(sz),num2str(e),num2str(id)});
if isempty(d), return; end
z=str2double(d); sz=z(1); e=z(2); id=z(3);
assert(all(isfinite(z) & round(z)==z) && ismember(id,Screen('Screens')) && sz>=20,'Invalid display values.');
assert(isempty(Screen('Windows')),'Close other PTB windows first.');
[w,rect]=Screen('OpenWindow',id,128);
guard=onCleanup(@()Screen('Close',w));
[cx,cy]=RectCenter(rect);
assert(e>=sz/2+15 && e+sz/2<=cx && sz<=2*cy,'Images overlap fixation or exceed screen. Reduce size or adjust distance.');
a=Screen('MakeTexture',w,A); b=Screen('MakeTexture',w,B);
ag=Screen('MakeTexture',w,ffsnoise.noise_color(A,true));
bg=Screen('MakeTexture',w,ffsnoise.noise_color(B,true));
textures=onCleanup(@()Screen('Close',[a b ag bg]));
info=true; shown=true;
while true
    Screen('FillRect',w,128);
    L=CenterRectOnPointd([0 0 sz sz],cx-e,cy);
    R=CenterRectOnPointd([0 0 sz sz],cx+e,cy);
    if swap, main=R; other=L; else, main=L; other=R; end
    if gray, original=ag; noise=bg; else, original=a; noise=b; end
    Screen('DrawTexture',w,original,[],main,180*inverted);
    Screen('DrawTexture',w,noise,[],other);
    Screen('FillOval',w,0,[cx-15 cy-15 cx+15 cy+15]);
    if info
        Screen('DrawText',w,sprintf('Size %d   Ecc %d   Gap %d px   |   Main %d deg   Gray %d',sz,e,2*e-sz,180*inverted,gray),12,12,0);
        Screen('DrawText',w,'Arrows: distance/size   I: invert main   G: grayscale   S: swap   H: hide   Esc: exit',12,45,0);
    end
    Screen('Flip',w);
    [~,key]=KbStrokeWait;
    if key(KbName('ESCAPE')), break; end
    if key(KbName('i')), inverted=~inverted; end
    if key(KbName('g')), gray=~gray; end
    if key(KbName('s')), swap=~swap; end
    if key(KbName('h')), info=~info; end
    e=min(floor(cx-sz/2),max(ceil(sz/2+15),e+5*(key(KbName('RightArrow'))-key(KbName('LeftArrow')))));
    sz=max(20,min([2*cy 2*(cx-e) 2*e-30 sz+10*(key(KbName('UpArrow'))-key(KbName('DownArrow')))]));
end
clear textures
end
