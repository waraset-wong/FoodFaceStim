function test_noise_windows
root=tempname; mkdir(root);
cleanup=onCleanup(@()rmdir(root,'s'));
base=fullfile(root,'gen_noise_log','Face');
a=ffsnoise.new_log_folder(base,'Save');
b=ffsnoise.new_log_folder(base,'Save');
assert(~strcmp(a,b));
for p={a,b}
    ffsnoise.noise_write(fullfile(p{1},'Face_preset.json'),struct('folder',p{1}));
end
assert(strcmp(ffsnoise.latest_preset(root,'Face'),fullfile(b,'Face_preset.json')));
assert(~isfile(ffsnoise.latest_preset(root,'Food')));
P=[1 1;1000 1;1000 1000;1 1000];
s=ffsnoise.noise_steps();
for action={'Apply','Cancel','X'}
    t=timer('StartDelay',0.6,'TimerFcn',@(~,~)clickEditor(action{1}));
    guard=onCleanup(@()delete(t));
    start(t);
    result=ffsnoise.noise_editor(s,P);
    assert(isempty(findall(groot,'Type','figure','Name','Noise settings | top to bottom')));
    assert(numel(result)==1+strcmp(action{1},'Apply'));
    clear guard
end
disp('Window and log checks passed');
end
function clickEditor(action)
f=findall(groot,'Type','figure','Name','Noise settings | top to bottom');
invoke(f,'Duplicate');
if strcmp(action,'X'), close(f); else, invoke(f,action); end
end
function invoke(f,label)
b=findobj(f,'Style','pushbutton','String',label);
feval(get(b,'Callback'),b,[]);
end
