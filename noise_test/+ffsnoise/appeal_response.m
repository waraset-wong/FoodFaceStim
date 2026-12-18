function [score,rt,pressed]=appeal_response(onset)
score=[]; rt=[]; pressed='';
keys={'w','e','r','t','space','u','i','o','p'};
codes=cellfun(@KbName,keys); esc=KbName('ESCAPE');
while true
    [down,t,key]=KbCheck;
    if down
        if key(esc), KbReleaseWait; return; end
        idx=find(key(codes));
        if numel(idx)==1 && nnz(key)==1
            score=idx-5; rt=t-onset; pressed=keys{idx};
            KbReleaseWait; return;
        end
        KbReleaseWait;
    end
    WaitSecs('YieldSecs',0.001);
end
end

