function run_setting_05_spiral_check
% No PTB window or experiment data required.
oldpath=path; restore=onCleanup(@()path(oldpath));
root=setting_path(); addpath(fullfile(root,'noise_test'));
for n=[10 20 24 50 256]
    g=repelem(1:6,n);
    for seed=1:20
        j=ffs_pair(g,seed);
        assert(isequal(sort(j),1:numel(g)) && all(j~=1:numel(g)) && isequal(g(j),g));
        assert(isequal(j,ffs_pair(g,seed)));
    end
end
p=[1 1;1000 1;1000 1000;1 1000];
a=ffsnoise.noise_steps(); a.effect='Spiral';
im=reshape(uint8(mod(1:3000000,251)),1000,1000,3);
s=ffsnoise.region_effect(im,p,a,2027);
a.effect='MainSub';
ref=ffsnoise.region_effect(s,p,a,2027);
assert(isequal(ref,ffs_spiral(im,2027)));
assert(isequal(ref(:,:,1),ffs_spiral(im(:,:,1),2027)));
disp('PASS | pairing, reproducibility, RGB and grayscale against noise_test');
end
