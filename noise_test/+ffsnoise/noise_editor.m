function result=noise_editor(steps,P)
result=steps;
f=figure('Name','Noise settings | top to bottom','NumberTitle','off',...
    'MenuBar','none','ToolBar','none','WindowStyle','modal','Position',[100 100 720 410],...
    'Resize','off','CloseRequestFcn',@(src,~)delete(src));
clean=onCleanup(@()disposeEditor(f));
movegui(f,'center');
list=uicontrol(f,'Style','listbox','Position',[16 108 550 280],...
    'FontName',get(groot,'FixedWidthFontName'),'FontSize',10);
labels={'Add Grid','Add Smear','Edit','Duplicate','Move up','Move down','Delete','Clear all'};
for k=1:numel(labels)
    uicontrol(f,'String',labels{k},'Position',[578 392-35*k 126 30],...
        'Callback',@(~,~)change(k));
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
        if isempty(rows), rows={'Add Grid or Smear to begin'}; end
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
            if n==0 && action>2, return; end
            switch action
                case {1,2,3}
                    if action==3
                        a=steps(idx);
                    else
                        idx=n+1; a=ffsnoise.noise_steps();
                        if action==1, a.effect='Grid'; end
                        a.seed=nextSeed(steps);
                    end
                    a=editStep(a);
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

function a=editStep(a)
prompts={'Repeat count (1 or more)','Starting seed (0..4294967295)'};
v=[a.times a.seed];
gridOn=strcmp(a.effect,'Grid');
if gridOn
    prompts=[prompts {'Grid N per side (2..100)','Tiles (0 = all, or 2..N squared)'}];
    v=[v a.grid a.tiles];
else
    prompts{end+1}='Smear distance px (1..300)'; v(end+1)=a.radius;
end
d=inputdlg(prompts(:),a.effect,1,cellstr(num2str(v(:),'%.0f')));
if isempty(d), a=[]; return; end
z=str2double(d);
assert(all(isfinite(z) & z>=0 & z==round(z)) && z(1)>=1 && z(1)<=flintmax && z(2)<2^32,'Use whole numbers within the indicated ranges.');
a.times=z(1); a.seed=z(2);
if gridOn
    assert(z(3)>=2 && z(3)<=100 && z(4)~=1 && z(4)<=z(3)^2,'Invalid grid or tile count.');
    a.grid=z(3); a.tiles=z(4);
else
    assert(z(3)>=1 && z(3)<=300,'Use 1..300 pixels.');
    a.radius=z(3);
end
end
