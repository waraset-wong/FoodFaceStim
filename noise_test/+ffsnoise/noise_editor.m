function result=noise_editor(steps,P)
result=steps;
f=figure('Name','Noise settings | top to bottom','NumberTitle','off',...
    'MenuBar','none','ToolBar','none','WindowStyle','modal','Position',[100 100 720 490],...
    'Resize','off','CloseRequestFcn',@(src,~)delete(src));
clean=onCleanup(@()disposeEditor(f));
movegui(f,'center');
list=uicontrol(f,'Style','listbox','Position',[16 108 550 360],...
    'FontName',get(groot,'FixedWidthFontName'),'FontSize',10);
labels={'Add Grid','Add Smear','Add Spiral','Add Main/Sub','Edit','Duplicate','Move up','Move down','Delete','Clear all'};
actions=[1 2 10 11 3 4 5 6 7 8];
for k=1:numel(labels)
    uicontrol(f,'String',labels{k},'Position',[578 472-35*k 126 30],...
        'Callback',@(~,~)change(actions(k)));
end
status=uicontrol(f,'Style','text','Position',[16 60 680 36],'HorizontalAlignment','left');
uicontrol(f,'String','Cancel','Position',[450 15 110 34],'Callback',@(~,~)delete(f));
uicontrol(f,'String','Apply','Position',[574 15 130 34],'Callback',@(~,~)change(9));
refreshList(1);
uiwait(f);
disposeEditor(f);
drawnow;

    function refreshList(idx)
        [~,rows]=ffsnoise.noise_summary(steps);
        if isempty(rows), rows={'Choose an effect to begin'}; end
        set(list,'Value',1,'String',rows);
        list.Value=max(1,min(idx,numel(rows)));
        status.String=sprintf('%d steps | %.0f total passes | 0 tiles = all occupied tiles\nAdd appends a step. Select a row to edit or move it. Seed increases by 1 per pass.',numel(steps),sum([steps.times]));
    end
    function change(action)
        try
            idx=list.Value; n=numel(steps);
            if action==9
                assert(n>0,'Add at least one step.');
                for j=1:n
                    if strcmp(steps(j).effect,'Grid'), ffsnoise.noise_edges(P,steps(j).grid); end
                end
                result=steps; delete(f); return;
            end
            if n==0 && action>2 && action<10, return; end
            switch action
                case {1,2,3,10,11}
                    if action==3
                        a=steps(idx);
                    else
                        idx=n+1; a=ffsnoise.noise_steps();
                        if action==1, a.effect='Grid'; end
                        if action==10, a.effect='Spiral'; end
                        if action==11, a.effect='MainSub'; end
                        a.seed=nextSeed(steps);
                    end
                    a=editStep(a,P);
                    if isempty(a), return; end
                    steps(idx)=orderfields(a,fieldnames(steps));
                case 4
                    a=steps(idx); a.seed=nextSeed(steps);
                    steps=[steps(1:idx) a steps(idx+1:end)]; idx=idx+1;
                case {5,6}
                    dest=idx+2*action-11;
                    if dest<1 || dest>n, return; end
                    steps([dest idx])=steps([idx dest]); idx=dest;
                case 7
                    steps(idx)=[];
                case 8
                    steps=reshape(steps([]),1,0);
            end
            refreshList(idx);
        catch err
            ffsnoise.noise_report(err);
        end
    end
end

function disposeEditor(fig)
if isgraphics(fig), delete(fig); end
end

function seed=nextSeed(steps)
seed=42;
if ~isempty(steps), seed=mod(max([steps.seed]+[steps.times]),2^32); end
end

function a=editStep(a,P)
prompts={'Repeat count (1 or more)','Starting seed (0..4294967295)'};
v=[a.times a.seed];
gridOn=strcmp(a.effect,'Grid');
if strcmp(a.effect,'Spiral')
    prompts={'Repeat count (positive integer)','Peak angle (radians, 0 to 100)',...
        'Radius (1-1413 px, 0 = auto ROI center, ignores X/Y)',...
        'Origin X (1-1000, left to right)','Origin Y (1-1000, top to bottom)'};
    d=inputdlg(prompts(:),'Spiral',1,{num2str(a.times);num2str(abs(a.strength),15);num2str(a.spiralRadius,15);num2str(a.originX,15);num2str(a.originY,15)});
    if isempty(d), a=[]; return; end
    z=str2double(d);
    assert(isreal(z) && all(isfinite(z)) && z(1)>=1 && z(1)<=flintmax && z(1)==fix(z(1)) && ...
        z(2)>=0 && z(2)<=100 && (z(3)==0 || (z(3)>=1 && z(3)<=1413)) && all(z(4:5)>=1 & z(4:5)<=1000), 'Check repeat, angle, radius and origin.');
    left='Left (CCW)'; right='Right (CW)';
    initial=left;
    if a.strength<0, initial=right; end
    choice=questdlg('Choose the visible rotation direction','Spiral direction',left,right,'Cancel',initial);
    if isempty(choice) || strcmp(choice,'Cancel'), a=[]; return; end
    if strcmp(choice,right), z(2)=-z(2); end
    a.times=z(1); a.strength=z(2); a.spiralRadius=z(3); a.originX=z(4); a.originY=z(5); return;
elseif strcmp(a.effect,'MainSub')
    prompts=[prompts {'Main per side (M x M)','Sub per Main side (S x S, minimum 2)'}];
    v=[v a.main a.sub];
elseif gridOn
    prompts=[prompts {'Grid N per side (2..100)','Tiles (0 = all, or 2..N squared)'}];
    v=[v a.grid a.tiles];
else
    prompts{end+1}='Smear distance px (1..300)'; v(end+1)=a.radius;
end
d=inputdlg(prompts(:),a.effect,1,cellstr(num2str(v(:),'%.0f')));
if isempty(d), a=[]; return; end
z=str2double(d);
assert(isreal(z) && all(isfinite(z) & z>=0 & z==round(z)) && z(1)>=1 && z(1)<=flintmax && z(2)<2^32,'Use whole numbers within the indicated ranges.');
a.times=z(1);
a.seed=z(2);
if strcmp(a.effect,'MainSub')
    assert(z(3)>=1 && z(4)>=2 && z(3)*z(4)<=min(max(P)-min(P)+1),'Use Main >= 1, Sub >= 2. Main x Sub must fit the selected area.');
    a.main=z(3); a.sub=z(4); return;
end
if gridOn
    assert(z(3)>=2 && z(3)<=100 && z(4)~=1 && z(4)<=z(3)^2,'Invalid grid or tile count.');
    a.grid=z(3); a.tiles=z(4);
else
    assert(z(3)>=1 && z(3)<=300,'Use 1..300 pixels.');
    a.radius=z(3);
end
end
