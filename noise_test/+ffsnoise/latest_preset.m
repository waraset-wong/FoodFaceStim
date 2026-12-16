function path=latest_preset(root,category)
name=[category '_preset.json'];
files=dir(fullfile(root,'gen_noise_log',category,'Save','*',name));
path=fullfile(root,category,name);
if ~isempty(files)
    [~,idx]=sort({files.folder});
    path=fullfile(files(idx(end)).folder,name);
end
end
