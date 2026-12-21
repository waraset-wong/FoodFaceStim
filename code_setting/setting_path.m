function root=setting_path()
here=fileparts(mfilename('fullpath'));
root=fileparts(here);
runtime=fullfile(root,'code_experment');
assert(isfile(fullfile(runtime,'ffs.m')),'Place code_setting beside code_experment.');
addpath(runtime,'-begin');
assert(strcmpi(which('ffs'),fullfile(runtime,'ffs.m')),'Another project shadows ffs.m. Set Current Folder to code_setting.');
end
