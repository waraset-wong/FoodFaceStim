function [label,rows]=noise_summary(steps)
if isempty(steps), label=''; rows={}; return; end
rows=cell(1,numel(steps)); names=rows;
for i=1:numel(steps)
    a=steps(i);
    if strcmp(a.effect,'Spiral')
        details=sprintf('%g rad R=%g (%g,%g)',abs(a.strength),a.spiralRadius,a.originX,a.originY);
        if a.spiralRadius==0, details=sprintf('%g rad, ROI auto',abs(a.strength)); end
    elseif strcmp(a.effect,'MainSub')
        details=sprintf('Main %dx%d Sub %dx%d',a.main,a.main,a.sub,a.sub);
    elseif strcmp(a.effect,'Grid')
        details=sprintf('%dx%d, tiles %d',a.grid,a.grid,a.tiles);
    else
        details=sprintf('%d px',a.radius);
    end
    names{i}=sprintf('%s x%d',a.effect,a.times);
    if strcmp(a.effect,'Spiral')
        dirLabel='Left';
        if a.strength<0, dirLabel='Right'; elseif a.strength==0, dirLabel='Off'; end
        names{i}=sprintf('Spiral %s x%d',dirLabel,a.times);
    end
    rows{i}=sprintf('%02d.  %-16s  %-24s  seed %.0f',i,names{i},details,a.seed);
    if strcmp(a.effect,'Spiral'), rows{i}=sprintf('%02d.  %-16s  %s',i,names{i},details); end
end
label=strjoin(names,' -> ');
end
