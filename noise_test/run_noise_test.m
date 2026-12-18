function run_noise_test
%% Display and noise defaults
image_size_px=600; eccentricity_px=325;
steps=ffsnoise.noise_steps(); legacyMode=0; np=4;
full=[1 1;1000 1;1000 1000;1 1000]; P=full;
root=fileparts(mfilename('fullpath'));
pictureDir=fullfile(fileparts(root),'picture');
if ~isfolder(pictureDir)
    fprintf('Missing picture folder: %s\n',pictureDir);
    pictureDir=fileparts(root);
end
fprintf('Opening image folder: %s\n',pictureDir);
[file,path]=uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.tif;*.tiff;*.gif;*.webp;*.avif','Images';'*.*','All files'},...
    'Select stimulus image',[pictureDir filesep]);
if isequal(file,0), return; end
source=fullfile(path,file);
fprintf('Selected image: %s\n',source);
try
    A=ffsnoise.noise_read(source);
catch err
    ffsnoise.noise_report(err); return;
end
types={'Face','Food','Other'};
choice=menu('Stimulus category',types{:});
if ~choice, return; end
category=types{choice};
base=fullfile(root,'gen_noise_log',category);
if ~isfolder(base), mkdir(base); end
preset=ffsnoise.latest_preset(root,category);
gray=false; inverted=false; swap=false; screenID=[]; fixPx=30; ratings=[];
if isfile(preset)
    use=menu(['Load saved ' category ' preset?'],'Settings only (full image)','Settings + saved outline','Start fresh');
    if ~use, return; end
    if use<3
        cfg=jsondecode(fileread(preset));
        steps=ffsnoise.noise_steps(cfg);
        if isfield(cfg,'legacy_mode')
            legacyMode=cfg.legacy_mode;
        elseif isfield(cfg,'mode') && cfg.mode>=3
            legacyMode=cfg.mode;
        end
        if isfield(cfg,'fixation_diameter_px'), fixPx=cfg.fixation_diameter_px; end
        gray=cfg.grayscale_both;
        inverted=cfg.main_rotation_deg==180; swap=strcmp(cfg.main_side,'right');
        image_size_px=cfg.image_size_px; eccentricity_px=cfg.eccentricity_px;
        if use==2, P=cfg.outline_xy; np=size(P,1); end
    end
end
f=figure('Name','Noise test | source coordinates','NumberTitle','off','Color','w');
cleanup=onCleanup(@()deleteIfOpen(f));
B=[]; ratings=[];
while isgraphics(f)
    %% Preview selection BEFORE processing
    figure(f); clf(f);
    preview=ffsnoise.noise_color(A,gray);
    ax=axes('Parent',f); image(ax,preview); axis(ax,'image'); hold(ax,'on');
    label=ffsnoise.noise_summary(steps);
    summary=label;
    if numel(label)>54, summary=sprintf('%d steps | %.0f passes',numel(steps),sum([steps.times])); end
    gridIdx=find(strcmp({steps.effect},'Grid'),1);
    hint='No grid';
    if ~isempty(gridIdx) && all(max(P)-min(P)+1>=steps(gridIdx).grid)
        g=steps(gridIdx).grid;
        hint=sprintf('Preview: first grid (step %d), %d x %d',gridIdx,g,g);
        E=ffsnoise.noise_edges(P,g);
        for i=2:g
            plot(ax,E([1 end],1)-.5,[1 1]*(E(i,2)-.5),'w:');
            plot(ax,[1 1]*(E(i,1)-.5),E([1 end],2)-.5,'w:');
        end
    end
    plot(ax,P([1:size(P,1) 1],1),P([1:size(P,1) 1],2),'co-','LineWidth',2,'MarkerFaceColor','k');
    title(ax,summary);
    xlabel(ax,sprintf('%d points | %s',np,hint)); drawnow;
    k=menu(sprintf('%s | Gray %d | PTB main %d deg',category,gray,180*inverted),'Click outline points','Enter coordinates','Full image','Noise settings',...
        'Generate / compare','PTB fullscreen','Save PNG + MAT + JSON preset','View unobstructed ROI','Toggle grayscale','Toggle PTB main rotation','Exit');
    if k==0 || k==11, return; end
    try
        if k==9
            gray=~gray; continue;
        elseif k==10
            inverted=~inverted; continue;
        elseif k==8
            title(ax,'ROI preview | click image to go back'); waitforbuttonpress; continue;
        elseif k<=3
            Q=full;
            if k<3
                d=inputdlg('Number of outline points (minimum 3)','Outline',1,{num2str(np)});
                if isempty(d), continue; end
                n=str2double(d{1});
                validateattributes(n,{'numeric'},{'scalar','integer','>=',3,'<=',1000000});
                Q=zeros(n,2);
                if k==1
                    cla(ax); image(ax,preview); axis(ax,'image'); hold(ax,'on');
                    for j=1:n
                        title(ax,sprintf('Point %d of %d | Auto-close after last point | Enter cancels',j,n));
                        [x,y]=ginput(1);
                        if isempty(x), break; end
                        Q(j,:)=round([x y]);
                        plot(ax,Q(max(1,j-1):j,1),Q(max(1,j-1):j,2),'ro-','MarkerFaceColor','y');
                    end
                    if isempty(x), continue; end
                    % Close only the displayed path. Keep exactly n saved vertices.
                    plot(ax,Q([n 1],1),Q([n 1],2),'r-','LineWidth',2);
                    drawnow;
                else
                    defaults=repmat({''},n,1);
                    if n==size(P,1), defaults=cellstr(num2str(P)); end
                    for first=1:8:n
                        rows=first:min(n,first+7);
                        prompts=arrayfun(@(i)sprintf('Point %d (x y)',i),rows,'UniformOutput',false);
                        d=inputdlg(prompts(:),'Outline order',1,defaults(rows));
                        if isempty(d), break; end
                        for j=1:numel(d)
                            pair=str2double(strsplit(strtrim(d{j})));
                            assert(numel(pair)==2,'Enter x y separated by space.');
                            Q(rows(j),:)=pair;
                        end
                    end
                    if isempty(d), continue; end
                end
            end
            ffsnoise.noise_polygon(Q);
            P=Q; np=size(P,1); B=[]; ratings=[];
            if k==1
                plot(ax,Q([1:n 1],1),Q([1:n 1],2),'co-','LineWidth',2,'MarkerFaceColor','k');
                title(ax,sprintf('Done | %d/%d points | Outline closed',n,n));
                drawnow;
                pause(0.8);
            end
        elseif k==4
            updated=ffsnoise.noise_editor(steps,P);
            if ~isequal(updated,steps)
                steps=updated; legacyMode=0; B=[]; ratings=[];
            end
        elseif k==5
            ratings=[];
            [B,moved]=ffsnoise.noise_sequence(A,P,steps,legacyMode,true);
            if ~isgraphics(f), return; end
            ffsnoise.compare_view(f,preview,ffsnoise.noise_color(B,gray),summary);
        else
            assert(~isempty(B),'Choose Generate / compare first.');
            if k==6
                [image_size_px,eccentricity_px,swap,inverted,gray,id,shown,fixPx,trialRatings]=ffsnoise.noise_screen(A,B,image_size_px,eccentricity_px,swap,inverted,gray,fixPx);
                if ~shown, continue; end
                screenID=id;
                ratings=trialRatings;
            end
            sides={'left','right'};
            cfg=struct('version',5,'fixation_diameter_px',fixPx,'category',category,'source_file',file,...
                'canvas_px',[1000 1000],'outline_xy',P,'points',np,...
                'steps',steps,'processing_order',label,'legacy_mode',legacyMode,...
                'tiles_moved_per_pass_by_step',moved,'seed_increment_per_pass',1,...
                'grayscale_both',gray,'gray_rgb_weights',[.299 .587 .114],...
                'main_rotation_deg',180*inverted,'noise_rotation_deg',0,...
                'main_side',sides{1+swap},'image_size_px',image_size_px,...
                'eccentricity_px',eccentricity_px,'gap_px',2*eccentricity_px-image_size_px,...
                'last_screen_id',screenID,'event','PTB_exit');
            cfg.appeal_preview=ratings;
            if k==6
                folder=ffsnoise.new_log_folder(base,'PTB');
                logPath=fullfile(folder,[category '_PTB.json']);
                ffsnoise.noise_write(logPath,cfg); disp(logPath);
            else
                cfg.event='Save';
                folder=ffsnoise.new_log_folder(base,'Save');
                imwrite(A,fullfile(folder,'original_1000.png'));
                imwrite(preview,fullfile(folder,'main.png'));
                imwrite(ffsnoise.noise_color(B,gray),fullfile(folder,'noise.png'));
                save(fullfile(folder,'settings.mat'),'source','steps','legacyMode','moved','np','P','image_size_px','eccentricity_px','cfg','gray','inverted','swap');
                ffsnoise.noise_write(fullfile(folder,[category '_settings.json']),cfg);
                ffsnoise.noise_write(fullfile(folder,[category '_preset.json']),cfg);
                disp(folder); uiwait(msgbox(folder,'Saved','none',struct('WindowStyle','modal','Interpreter','none')));
            end
        end
    catch err
        ffsnoise.noise_report(err);
    end
end
end
function deleteIfOpen(f)
if isgraphics(f), delete(f); end
end
