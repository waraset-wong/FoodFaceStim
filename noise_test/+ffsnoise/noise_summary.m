function [label,rows]=noise_summary(steps)
if isempty(steps), label=''; rows={}; return; end
rows=cell(1,numel(steps)); names=rows;
for i=1:numel(steps)
    a=steps(i);
    if strcmp(a.effect,'Grid')
        details=sprintf('%dx%d, tiles %d',a.grid,a.grid,a.tiles);
    else
        details=sprintf('%d px',a.radius);
    end
    names{i}=sprintf('%s x%d',a.effect,a.times);
    rows{i}=sprintf('%02d.  %-16s  %-24s  seed %.0f',i,names{i},details,a.seed);
end
label=strjoin(names,' -> ');
end
