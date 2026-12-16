function noise_report(err)
detail=getReport(err,'extended','hyperlinks','off');
fprintf(2,'%s\n',detail);
msg=err.message;
for i=1:min(3,numel(err.stack))
    msg=sprintf('%s\n%s (line %d)',msg,err.stack(i).name,err.stack(i).line);
end
uiwait(errordlg(msg,'Noise test','modal'));
end
