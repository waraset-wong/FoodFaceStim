function [B,moved]=noise_sequence(A,P,steps,legacyMode,showProgress)
if nargin<4, legacyMode=0; end
if nargin<5, showProgress=false; end
assert(~isempty(steps),'Add a step first.');
B=A; moved=zeros(1,numel(steps));
% Old two-effect presets used one shared random stream.
if ismember(legacyMode,[3 4])
    j=find(strcmp({steps.effect},'Grid'),1);
    [B,map]=ffsnoise.make_noise(A,P,legacyMode,steps(j).grid,steps(3-j).radius,steps(j).seed,steps(j).tiles);
    moved(j)=nnz(map(:)~=(1:numel(map))');
    return;
end
total=sum([steps.times]); done=0;
if showProgress
    w=waitbar(0,'Preparing noise','CreateCancelBtn','delete(gcbf)');
    guard=onCleanup(@()closeProgress(w));
end
for i=1:numel(steps)
    a=steps(i); mode=1+strcmp(a.effect,'Grid');
    for pass=1:a.times
        if showProgress
            drawnow;
            if ~isgraphics(w), error('Generation cancelled.'); end
            waitbar(done/total,w,sprintf('Step %d/%d | %s | Pass %.0f/%.0f',i,numel(steps),a.effect,pass,a.times));
        end
        seed=mod(a.seed+mod(pass-1,2^32),2^32);
        try
            if any(strcmp(a.effect,{'Spiral','MainSub'}))
                [B,map]=ffsnoise.region_effect(B,P,a,seed);
            else
                [B,map]=ffsnoise.make_noise(B,P,mode,a.grid,a.radius,seed,a.tiles);
            end
        catch err
            fprintf(2,'Step %d (%s), pass %.0f\n',i,a.effect,pass);
            rethrow(err);
        end
        if ~isempty(map), moved(i)=nnz(map(:)~=(1:numel(map))'); end
        done=done+1;
    end
end
end
function closeProgress(w)
if isgraphics(w), delete(w); end
end
