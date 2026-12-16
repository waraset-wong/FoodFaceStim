function compare_view(f,A,B,label)
% All graphics and callbacks belong to the original preview figure.
figure(f); clf(f);
left=axes('Parent',f,'Position',[.025 .15 .46 .74]);
right=axes('Parent',f,'Position',[.515 .15 .46 .74]);
image(left,A); axis(left,'image'); axis(left,'off'); title(left,'Original');
image(right,B); axis(right,'image'); axis(right,'off'); title(right,label,'Interpreter','none');
back=@(~,~)uiresume(f);
uicontrol('Parent',f,'Style','pushbutton','String','Back to menu',...
    'Units','normalized','Position',[.35 .025 .3 .08],'Callback',back);
guard=onCleanup(@()resetView(f));
set(f,'WindowButtonDownFcn',back,'WindowKeyPressFcn',back);
uiwait(f);
end
function resetView(f)
if isgraphics(f)
    set(f,'WindowButtonDownFcn',[],'WindowKeyPressFcn',[]);
    clf(f);
end
end
