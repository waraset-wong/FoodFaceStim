function noise_write(path,cfg)
tmp=[tempname(fileparts(path)) '.json'];
fid=fopen(tmp,'wb');
assert(fid>=0,'Cannot write settings in this folder.');
bytes=unicode2native(jsonencode(cfg),'UTF-8');
n=fwrite(fid,bytes,'uint8');
status=fclose(fid);
assert(n==numel(bytes) && status==0,'Settings write failed.');
assert(~isfile(path),'Refusing to replace an existing log.');
movefile(tmp,path);
end
