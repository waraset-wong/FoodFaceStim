function summary=run_setting_08_check_noise()
% Run from code_setting. Read-only for stimuli and orders.
root=setting_path();
out=fullfile(root,'noise_reports',datestr(now,'yyyymmdd_HHMMSS_FFF'));
assert(~isfolder(out),'Report already exists. Retry in a second.'); mkdir(out);
summary=cell(0,6); groups=cell(0,4); issues=cell(0,4);
sets={'demo','use','practice'}; faces=[20 24 10];
labels={'positive','neutral','negative'};
food={'food_positive','food_neutral','food_negative','object_positive','object_neutral','object_negative'};
for face=0:1
    for k=1:3
        s=sets{k};
        if face
            dataset=['face_' s]; names=labels; n=faces(k);
        else
            dataset=['food_' s]; names=food; n=256; if k==3, n=10; end
        end
        base=fullfile(root,'picture',dataset); folder=fullfile(base,'noise');
        total=n*numel(names); good=0; errs=0; extra=0;
        fprintf('Checking %s | %d images\n',dataset,total);
        % Independent filenames prevent an incomplete database from passing.
        expected=cell(total,1); metaOK=false;
        if face, meta=fullfile(base,'noise_spiral_map.mat');
        else, meta=fullfile(base,'image_database_noise.mat'); end
        try
            a=load(meta);
            if face
                t=ffs_face('catalog',root,dataset);
                assert(height(t)==total && isequal(a.t,t),'Face catalog mismatch');
                seeds=a.noise_seed;
            else
                db=a.db;
                assert(strcmp(db.picture_set,s) && strcmp(db.noise_method,'spiral13_r500_main10_sub5'),'Wrong method or set');
                assert(isequal(db.image_global_id,1:total) && numel(db.image_scramble_path)==total,'Invalid IDs or paths');
                seeds=db.noise_seed;
            end
            assert(numel(seeds)==total && all(isfinite(seeds(:))),'Invalid seeds');
            metaOK=true;
        catch ME
            errs=errs+1; issues(end+1,:)={dataset,'FAIL',meta,ME.message};
        end
        for g=1:numel(names)
            group=names{g}; count=0;
            fprintf('  %s | %d files\n',group,n); drawnow;
            for j=1:n
                if face
                    id=3*(j-1)+g;
                    stem=sprintf('face_%03d_%s',j,group);
                    src=fullfile(base,'prepared','upright',[stem '.png']);
                    rel=[stem '_noise.png'];
                else
                    id=n*(g-1)+j;
                    stem=sprintf('%s_%s_%03d',s,group,j);
                    src=fullfile(base,'main',group,[stem '.png']);
                    rel=fullfile(group,[stem '_noise.png']);
                end
                expected{id}=rel; file=fullfile(folder,rel);
                try
                    assert(isfile(file),'Missing noise');
                    [y,map,alpha]=imread(file);
                    assert(isa(y,'uint8') && isempty(map) && isempty(alpha) && size(y,1)==1000 && size(y,2)==1000,'Expected 1000 x 1000 uint8 PNG');
                    info=imfinfo(file); assert(numel(info)==1 && strcmpi(info.Format,'png'),'Invalid PNG');
                    if ~metaOK, continue; end
                    if face
                        assert(strcmp(t.stem(id),stem),'Face ID mismatch');
                    else
                        path=fullfile('picture',dataset,'noise',rel);
                        assert(strcmp(strrep(db.image_scramble_path{id},char(92),'/'),strrep(path,char(92),'/')),'Wrong noise path in database');
                        assert(strcmp(db.image_name{id},[stem '.png']) && strcmp(db.image_scramble_name{id},[stem '_noise.png']),'Wrong database name');
                    end
                    x=imread(src);
                    if face
                        assert(isequal(x,imread(fullfile(base,'upright',[stem '.png']))),'Installed face differs from prepared');
                    end
                    assert(isequal(y,ffs_spiral(x,seeds(id))),'Noise differs from Spiral + Main 10x10 Sub 5x5');
                    count=count+1;
                catch ME
                    errs=errs+1; issues(end+1,:)={dataset,'FAIL',file,ME.message};
                end
            end
            groups(end+1,:)={dataset,group,count,n}; good=good+count;
        end
        if isfolder(folder)
            files=dir(fullfile(folder,'**','*')); files=files(~[files.isdir]);
            for j=1:numel(files)
                f=files(j);
                if any(strcmpi(f.name,{'Thumbs.db','desktop.ini','.DS_Store'})), continue; end
                file=fullfile(f.folder,f.name);
                if ~any(strcmp(file(numel(folder)+2:end),expected))
                    extra=extra+1; issues(end+1,:)={dataset,'REVIEW',file,'Unexpected file'};
                end
            end
        end
        status='PASS';
        if errs>0 || good~=total, status='FAIL'; elseif extra>0, status='REVIEW'; end
        summary(end+1,:)={dataset,status,good,total,errs,extra};
        fprintf('%-16s %-7s %d/%d verified | errors %d | extra %d\n',dataset,status,good,total,errs,extra);
    end
end
summary=cell2table(summary,'VariableNames',{'Dataset','Status','Verified','Expected','Errors','Extra'});
writetable(summary,fullfile(out,'summary.csv'));
writecell([{'Dataset','Group','Verified','Expected'};groups],fullfile(out,'groups.csv'));
writecell([{'Dataset','Severity','Path','Reason'};issues],fullfile(out,'issues.csv'));
disp(summary);
overall='PASS';
if any(strcmp(summary.Status,'FAIL')), overall='FAIL';
elseif any(strcmp(summary.Status,'REVIEW')), overall='REVIEW'; end
fprintf('OVERALL: %s | %d/%d verified\nReports: %s\n',overall,sum(summary.Verified),sum(summary.Expected),out);
end
