function run_noise_test
%% Display and noise defaults
image_size_px=600; eccentricity_px=325;
g=10; r=60; seed=42; mode=1; count=0; np=4;
full=[1 1;1000 1;1000 1000;1 1000]; P=full;
[file,path]=uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.tif;*.tiff;*.gif;*.webp;*.avif','Images';'*.*','All files'});
if isequal(file,0), return; end
source=fullfile(path,file);
A=noise_read(source);
root=fileparts(mfilename('fullpath'));
types={'Face','Food','Other'};
choice=menu('Stimulus category',types{:});
if ~choice, return; end
category=types{choice};
base=fullfile(root,category);
if ~isfolder(base), mkdir(base); end
preset=fullfile(base,[category '_preset.json']);
gray=false; inverted=false; swap=false; screenID=[];
if isfile(preset)
    use=menu(['Load saved ' category ' preset?'],'Settings only (full image)','Settings + saved outline','Start fresh');
    if ~use, return; end
    if use<3
        cfg=jsondecode(fileread(preset));
        mode=cfg.mode; g=cfg.grid_per_side; count=cfg.tiles_requested_zero_means_all;
        r=cfg.smear_distance_px; seed=cfg.seed; gray=cfg.grayscale_both;
        inverted=cfg.main_rotation_deg==180; swap=strcmp(cfg.main_side,'right');
        image_size_px=cfg.image_size_px; eccentricity_px=cfg.eccentricity_px;
        if use==2, P=cfg.outline_xy; np=size(P,1); end
    end
end
f=figure('Name','Noise test | source coordinates','NumberTitle','off','Color','w');
cleanup=onCleanup(@()deleteIfOpen(f));
B=[]; names={'Sharp smear','Grid scramble','Grid then Smear','Smear then Grid'};
orders={'smear','grid','grid_then_smear','smear_then_grid'};
while isgraphics(f)
    %% Preview selection BEFORE processing
    figure(f); clf(f);
    preview=noise_color(A,gray);
    ax=axes('Parent',f); image(ax,preview); axis(ax,'image'); hold(ax,'on');
    if mode~=1
        E=noise_edges(P,g);
        for i=2:g
            plot(ax,E([1 end],1)-.5,[1 1]*(E(i,2)-.5),'w:');
            plot(ax,[1 1]*(E(i,1)-.5),E([1 end],2)-.5,'w:');
        end
    end
    plot(ax,P([1:size(P,1) 1],1),P([1:size(P,1) 1],2),'co-','LineWidth',2,'MarkerFaceColor','k');
    title(ax,sprintf('%s | grid %d | radius %d | seed %d',names{mode},g,r,seed));
    xlabel(ax,sprintf('%d points | tiles to move: %d (0 = all)',size(P,1),count)); drawnow;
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
            noise_polygon(Q);
            if mode~=1, noise_edges(Q,g); end
            P=Q; np=size(P,1); B=[];
            if k==1
                plot(ax,Q([1:n 1],1),Q([1:n 1],2),'co-','LineWidth',2,'MarkerFaceColor','k');
                title(ax,sprintf('Done | %d/%d points | Outline closed',n,n));
                drawnow;
                pause(0.8);
            end
        elseif k==4
            smear=questdlg('Apply sharp smear?','Smear','Yes','No','Cancel','Yes');
            if ~ismember(string(smear),["Yes" "No"]), continue; end
            gridOn=questdlg('Shuffle grid tiles?','Grid','Yes','No','Cancel','Yes');
            if ~ismember(string(gridOn),["Yes" "No"]), continue; end
            m=strcmp(smear,'Yes')+2*strcmp(gridOn,'Yes');
            assert(m>0,'Enable smear or grid. Use Full image to select the entire picture.');
            if m==3
                options={'Grid then Smear','Smear then Grid'};
                pick=questdlg('Which effect should run first?','Processing order',...
                    options{1},options{2},'Cancel',options{1+(mode==4)});
                if isempty(pick) || strcmp(pick,'Cancel'), continue; end
                m=3+strcmp(pick,options{2});
            end
            prompts={'Seed (0..4294967295)'};
            values=seed;
            if m~=1
                prompts=[prompts {'Grid N per side (2..100)','Tiles to move (0 = all occupied, or 2..N^2)'}];
                values=[values g count];
            end
            if m~=2
                prompts{end+1}='Smear distance in pixels (1..300)';
                values(end+1)=r;
            end
            d=inputdlg(prompts(:),'Noise settings',1,cellstr(num2str(values(:),'%d')));
            if isempty(d), continue; end
            z=str2double(d);
            assert(all(isfinite(z) & z==round(z) & z>=0) && z(1)<2^32,'Enter nonnegative integers in range.');
            if m~=1
                noise_edges(P,z(2));
                assert(z(2)>=2 && z(3)~=1 && z(3)<=z(2)^2,'Invalid grid or tile count.');
            end
            if m~=2
                assert(z(end)>=1 && z(end)<=300,'Use 1..300 pixels.');
                r=z(end);
            end
            if m~=1, g=z(2); count=z(3); end
            mode=m; seed=z(1); B=[];
        elseif k==5
            %% Generate only on explicit confirmation
            [B,map]=make_noise(A,P,mode,g,r,seed,count);
            clf(f); subplot(1,2,1); image(preview); axis image off; title('Original');
            subplot(1,2,2); image(noise_color(B,gray)); axis image off; title(names{mode});
            drawnow; sgtitle('Click to return'); waitforbuttonpress;
        else
            assert(~isempty(B),'Choose Generate / compare first.');
            if k==6
                [image_size_px,eccentricity_px,swap,inverted,gray,id,shown]=noise_screen(A,B,image_size_px,eccentricity_px,swap,inverted,gray);
                if ~shown, continue; end
                screenID=id;
            end
            sides={'left','right'};
            cfg=struct('version',3,'category',category,'source_file',file,...
                'canvas_px',[1000 1000],'outline_xy',P,'points',np,...
                'mode',mode,'noise',names{mode},'processing_order',orders{mode},'seed',seed,'grid_enabled',mode~=1,...
                'grid_per_side',g,'tiles_requested_zero_means_all',count,...
                'tiles_moved',nnz(map(:)~=reshape(1:numel(map),[],1)),...
                'smear_enabled',mode~=2,'smear_distance_px',r,...
                'grayscale_both',gray,'gray_rgb_weights',[.299 .587 .114],...
                'main_rotation_deg',180*inverted,'noise_rotation_deg',0,...
                'main_side',sides{1+swap},'image_size_px',image_size_px,...
                'eccentricity_px',eccentricity_px,'gap_px',2*eccentricity_px-image_size_px,...
                'last_screen_id',screenID,'event','PTB_exit');
            if k==6
                logPath=[tempname(base) '_' category '_PTB.json'];
                noise_write(logPath,cfg); disp(logPath);
            else
                cfg.event='Save';
                folder=tempname(base); mkdir(folder);
                imwrite(A,fullfile(folder,'original_1000.png'));
                imwrite(preview,fullfile(folder,'main.png'));
                imwrite(noise_color(B,gray),fullfile(folder,'noise.png'));
                save(fullfile(folder,'settings.mat'),'source','count','np','P','mode','g','r','seed','map','image_size_px','eccentricity_px','cfg','gray','inverted','swap');
                noise_write(fullfile(folder,[category '_settings.json']),cfg);
                noise_write(preset,cfg);
                disp(folder); uiwait(msgbox(folder,'Saved','none',struct('WindowStyle','modal','Interpreter','none')));
            end
        end
    catch err
        uiwait(errordlg(err.message,'Noise test'));
    end
end
end
function deleteIfOpen(f)
if isgraphics(f), delete(f); end
end
