function layout=appeal_screen(w,cx,cy,layout,sz)
% Run 4 trial layout from code_experment/ffs.m. Draw over the preview.
oldFont=Screen('TextFont',w);
oldStyle=Screen('TextStyle',w);
oldSize=Screen('TextSize',w);
guard=onCleanup(@()restoreText(w,oldFont,oldStyle,oldSize));
Screen('TextFont',w,'Arial');
Screen('TextStyle',w,1);
if nargin==3
    scale=min([1 cx/960 cy/540]);
    layout.gap=max(2,round(6*scale));
    layout.sizes=round([30 30 24]*scale);
    layout.words={{'Appeal rating'},arrayfun(@num2str,-4:4,'UniformOutput',false),...
        {'Extremely unappealing','Neutral','Extremely appealing'}};
    anchors={0,-4:4,[-4 0 4]};
    for r=1:3
        Screen('TextSize',w,layout.sizes(r));
        [~,ref]=Screen('TextBounds',w,'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-+',0,0,1);
        words=layout.words{r}; bounds=zeros(numel(words),4);
        for k=1:numel(words)
            [~,b]=Screen('TextBounds',w,words{k},0,0,1);
            bounds(k,:)=b;
        end
        x=cx+anchors{r}(:)*.075*(2*cx)-(bounds(:,1)+bounds(:,3))/2;
        left=x+bounds(:,1); right=x+bounds(:,3);
        assert(all(left>=0 & right<=2*cx) && all(right(1:end-1)<=left(2:end)),'Rating labels do not fit.');
        layout.x{r}=x;
        layout.top(r)=min([ref(2);bounds(:,2)]);
        layout.h(r)=ceil(max([ref(4);bounds(:,4)])-layout.top(r));
    end
    layout.maxSize=floor(2*(cy-sum(layout.h)-4*layout.gap));
    return
end
bottom=cy+sz/2;
y=bottom+layout.gap+(2*cy-bottom-sum(layout.h)-4*layout.gap)/2;
for r=1:3
    Screen('TextSize',w,layout.sizes(r));
    for k=1:numel(layout.words{r})
        Screen('DrawText',w,layout.words{r}{k},layout.x{r}(k),y-layout.top(r),0,[],1);
    end
    y=y+layout.h(r)+layout.gap;
end
end

function restoreText(w,font,style,sz)
Screen('TextFont',w,font);
Screen('TextStyle',w,style);
Screen('TextSize',w,sz);
end
