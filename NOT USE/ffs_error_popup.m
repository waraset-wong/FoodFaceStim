function ffs_error_popup(ME,program)
% Report uncaught runtime errors after display/queue cleanup. No data changes.
% Keep original stack in Command Window; popup remains dismissible.
fprintf(2,'\n========== %s | ERROR ==========\n%s\n',program,getReport(ME,'extended','hyperlinks','off'));
try
    if endsWith(ME.identifier,':Abort')
        msgbox(ME.message,[program ' | Aborted'],'warn','modal');
    else
        location='';
        if ~isempty(ME.stack), location=sprintf('\n\nFile: %s (line %d)',ME.stack(1).name,ME.stack(1).line); end
        lines=regexp(sprintf('%s%s\n\nSee Command Window for the full error stack.',ME.message,location),'\n','split');
        errordlg(lines,[program ' | Error'],'modal');
    end
    drawnow;
catch popupError
    fprintf(2,'[POPUP UNAVAILABLE] %s\n',popupError.message);
end
end
