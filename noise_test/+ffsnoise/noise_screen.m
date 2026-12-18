function [sz,e,swap,inverted,gray,id,shown,fixPx,ratings]=noise_screen(A,B,sz,e,swap,inverted,gray,fixPx)
%% Psychtoolbox preview only, return final settings on Esc
if nargin<8, fixPx=30; end
ratings=[]; shown=false;
KbName('UnifyKeyNames');
id=max(Screen('Screens'));
[W,H]=Screen('WindowSize',id);
d=inputdlg({'Image size px','Eccentricity px (center to center)','Screen ID','Fixation diameter (px)'},...
    sprintf('Preview %d x %d',W,H),1,{num2str(sz),num2str(e),num2str(id),num2str(fixPx)});
if isempty(d), return; end
z=str2double(d); sz=z(1); e=z(2); id=z(3); fixPx=z(4);
assert(isreal(z) && fixPx>=1 && all(isfinite(z) & round(z)==z) && ismember(id,Screen('Screens')) && sz>=20,'Invalid display values.');
assert(isempty(Screen('Windows')),'Close other PTB windows first.');
[w,rect]=Screen('OpenWindow',id,128);
guard=onCleanup(@()Screen('Close',w));
[cx,cy]=RectCenter(rect);
assert(e>=sz/2+fixPx/2 && e+sz/2<=cx && sz<=2*cy,'Images overlap fixation or exceed screen. Reduce size or adjust distance.');
a=Screen('MakeTexture',w,A); b=Screen('MakeTexture',w,B);
ag=Screen('MakeTexture',w,ffsnoise.noise_color(A,true));
bg=Screen('MakeTexture',w,ffsnoise.noise_color(B,true));
textures=onCleanup(@()Screen('Close',[a b ag bg]));
layout=ffsnoise.appeal_screen(w,cx,cy);
assert(sz<=layout.maxSize,'Reduce image size to %d px or less for the rating scale.',layout.maxSize);
armed=false; info=true; last='';
Screen('TextSize',w,18); shown=true;
while true
    Screen('FillRect',w,128);
    L=CenterRectOnPointd([0 0 sz sz],cx-e,cy);
    R=CenterRectOnPointd([0 0 sz sz],cx+e,cy);
    if swap, main=R; other=L; else, main=L; other=R; end
    if gray, original=ag; noise=bg; else, original=a; noise=b; end
    Screen('DrawTexture',w,original,[],main,180*inverted);
    Screen('DrawTexture',w,noise,[],other);
    Screen('FillOval',w,0,CenterRectOnPointd([0 0 fixPx fixPx],cx,cy));
    ffsnoise.appeal_screen(w,cx,cy,layout,sz);
    if info && ~armed
        Screen('DrawText',w,sprintf('Size %d   Ecc %d   Gap %d px   |   Main %d deg   Gray %d   Fix %d px   %s',sz,e,2*e-sz,180*inverted,gray,fixPx,last),12,12,0);
        Screen('DrawText',w,'J/K: smaller/larger fixation    A: appeal rating',12,73,0);
        Screen('DrawText',w,'Arrows: distance/size   I: invert main   G: grayscale   S: swap   H: hide   Esc: exit',12,45,0);
    end
    [~,onset]=Screen('Flip',w);
    if ~armed
        [~,key]=KbStrokeWait;
    end
    if armed
        armed=false;
        [score,rt,pressed]=ffsnoise.appeal_response(onset);
        if ~isempty(score)
            row=struct('rt_reference','armed_preview_flip','rate_appealing',score,'rt_appealing',rt,'key',pressed,...
                'fixation_diameter_px',fixPx,'image_size_px',sz,'eccentricity_px',e,...
                'main_right',swap,'inverted',inverted,'gray',gray);
            if isempty(ratings), ratings=row; else, ratings(end+1)=row; end
            last=sprintf('Appeal %+d (%.3f s)',score,rt);
        end
        continue;
    end
    if key(KbName('ESCAPE')), break; end
    if key(KbName('i')), inverted=~inverted; end
    if key(KbName('g')), gray=~gray; end
    if key(KbName('s')), swap=~swap; end
    if key(KbName('h')), info=~info; end
    if key(KbName('a')), armed=true; continue; end
    fixPx=max(1,min(2*e-sz,fixPx+key(KbName('k'))-key(KbName('j'))));
    e=min(floor(cx-sz/2),max(ceil(sz/2+fixPx/2),e+5*(key(KbName('RightArrow'))-key(KbName('LeftArrow')))));
    sz=max(20,min([layout.maxSize 2*(cx-e) 2*e-fixPx sz+10*(key(KbName('UpArrow'))-key(KbName('DownArrow')))]));
end
clear textures
end
