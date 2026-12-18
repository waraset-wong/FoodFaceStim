function guard = ffs_input_guard(baseline)
% Call after display validation. Scripts must clear guard on both exit paths.
allowed = [KbName('ESCAPE') KbName('space')];
if ~baseline
    for key = 'wertuiop'
        allowed = [allowed KbName(key)]; %#ok<AGROW>
    end
end
previous = RestrictKeysForKbCheck(unique(allowed));
guard = onCleanup(@()restoreInput(previous));
% Suppress MATLAB echo without reserving the Run4 keyboard queue.
ListenChar(-1);
HideCursor;
end

function restoreInput(previous)
try
    ListenChar(0);
catch err
    fprintf(2,'ListenChar reset failed: %s\n',err.message);
end
try
    RestrictKeysForKbCheck(previous);
catch err
    fprintf(2,'Key filter reset failed: %s\n',err.message);
end
try
    ShowCursor;
catch err
    fprintf(2,'ShowCursor failed: %s\n',err.message);
end
end
