function folder=new_log_folder(base,event)
parent=fullfile(base,event);
if ~isfolder(parent), mkdir(parent); end
stamp=datestr(now,'yyyymmdd_HHMMSS_FFF');
for i=1:1000
    folder=fullfile(parent,sprintf('%s_%03d',stamp,i));
    if isfolder(folder) || isfile(folder), continue; end
    [ok,msg,id]=mkdir(folder);
    if ok && isempty(id), return; end
    if ~ok && ~isfolder(folder), error('%s',msg); end
end
error('Cannot allocate a new output folder.');
end
