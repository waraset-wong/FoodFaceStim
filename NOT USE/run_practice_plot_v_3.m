%% FoodFaceStim V3 | Practice quality check (not research data)
clear; clc; close all;
try % Catch runtime errors from settings, preparation, execution and saving.
%% 01 | EDIT PARAMETER SUBJECT
subNum=1001;
day=1; % 1: categorization accuracy; 2/3: appeal response rate
%% 02 | EDIT PARAMETER SETTING PROGRAM
save_plot=0; % 1: overwrite practice QC figure and summary only
confirm_before_start = true; % Popup Start / Cancel
%% 03 | CODE EXPERIMENT
if ~ffs('confirm',confirm_before_start,sprintf('Practice QC | subject=%d | day=%d | save plot=%d',subNum,day,save_plot)), return; end
root=fileparts(mfilename('fullpath'));
validateattributes(subNum,{'numeric'},{'scalar','integer','positive'});
assert(isscalar(day) && ismember(day,1:3),'Invalid day');
folder=fullfile(root,'data',sprintf('sub%d',subNum),sprintf('day%d',day));
file=fullfile(folder,sprintf('day%d_practice.mat',day));
assert(isfile(file),'Practice result missing: %s',file);
A=load(file,'p'); p=A.p;
assert(p.subNum==subNum && p.day==day && p.practice_mode && strcmp(p.picture_set,'practice') && p.completed_block && all(p.completed_trial),'Invalid practice result');
n=p.n_trial; type=double(p.image_type_food_object(:)); side=double(p.position_right_left(:));
cond=double(p.condition(:)); rating=double(p.rate_appealing(:)); rt=double(p.rt_appealing(:));
qc=struct('subNum',subNum,'day',day,'n_trial',n,'practice_mode',true);
if day==1
    c=double(p.response_correct_incorrect_unsure(:)); success=c==1;
    qc.correct=sum(c==1); qc.incorrect=sum(c==2); qc.unsure=sum(c==3);
    qc.accuracy=mean(success); label='Categorization accuracy (%)';
    qc.confusion=accumarray([type double(p.response_food_object_unsure(:))],1,[2 3]);
    fprintf('Correct=%d | Incorrect=%d | Unsure=%d | Accuracy=%.1f%%\n',qc.correct,qc.incorrect,qc.unsure,100*qc.accuracy);
    disp('Confusion matrix: actual Food/Object x response Food/Object/Unsure'); disp(qc.confusion);
else
    success=isfinite(rating) & isfinite(rt) & rt>=0 & rt<2;
    qc.answered=sum(success); qc.timeout=n-qc.answered; qc.response_rate=mean(success);
    label='Response within 2 s (%)';
    fprintf('Answered=%d | Timeout=%d | Response rate=%.1f%% (not accuracy)\n',qc.answered,qc.timeout,100*qc.response_rate);
end
qc.by_condition=nan(1,12); qc.condition_n=zeros(1,12);
for k=1:12, ix=cond==k; qc.condition_n(k)=sum(ix); qc.by_condition(k)=mean(success(ix)); end
qc.by_type_side=nan(2,2);
for t=1:2, for s=1:2, qc.by_type_side(t,s)=mean(success(type==t & side==s)); end, end
qc.median_appeal_rt=median(rt(isfinite(rt)));
qc.mean_stim_duration=mean(double(p.actual_stim_duration(:)),'omitnan');
qc.missed_flip_count=sum(p.missed_flip>0);
if isfield(p,'actual_iti'), qc.mean_iti=mean(double(p.actual_iti(:)),'omitnan'); end
if day==1, qc.median_cat_rt=median(double(p.rt_categorization(:)),'omitnan'); end
fprintf('Median appeal RT=%.3f s | Mean stimulus=%.4f s | Missed flip trials=%d\n',qc.median_appeal_rt,qc.mean_stim_duration,qc.missed_flip_count);
fig=figure('Name',sprintf('Practice QC | Subject %d | Day %d',subNum,day),'Color','w');
subplot(2,2,1); bar(100*qc.by_type_side); set(gca,'XTickLabel',{'Food','Object'}); legend('Right','Left','Location','best'); ylim([0 105]); ylabel(label); grid on;
subplot(2,2,2); bar(1:12,100*qc.by_condition); ylim([0 105]); xticks(1:12); xlabel('Condition ID'); ylabel(label); grid on;
subplot(2,2,3); hold on; counts=zeros(2,9); for t=1:2, for j=1:9, counts(t,j)=sum(type==t & rating==j-5); end, end
b=bar(-4:4,counts','grouped'); b(1).FaceColor=[.65 .65 .65]; b(2).FaceColor=[.65 .65 .65]; b(2).LineStyle='--'; legend('Food','Object','Location','best'); xlabel('Appeal rating'); ylabel('Count'); grid on;
subplot(2,2,4); plot(1:n,rt,'o-'); if day~=1, yline(2,'r--'); end; xlabel('Trial'); ylabel('Appeal RT (s)'); grid on;
sgtitle(sprintf('Practice only | Subject %d | Day %d | N=%d',subNum,day,n));
if day==1
    figure('Name','Practice confusion matrix','Color','w'); imagesc(qc.confusion); colorbar; axis tight; xticks(1:3); yticks(1:2); xticklabels({'Food','Object','Unsure'}); yticklabels({'Food','Object'}); xlabel('Response'); ylabel('Actual'); title('Categorization confusion matrix');
    for i=1:2, for j=1:3, text(j,i,num2str(qc.confusion(i,j)),'HorizontalAlignment','center','Color','w','FontWeight','bold'); end,end
end
%% 04 | SAVE
if save_plot
    prefix=fullfile(folder,sprintf('day%d_practice_qc',day));
    save([prefix '.mat'],'qc'); savefig(fig,[prefix '.fig']); print(fig,[prefix '.png'],'-dpng','-r150');
    fprintf('Saved practice QC: %s\n',prefix);
end
catch ME_outer
    ffs_error_popup(ME_outer,'Practice plot');
    rethrow(ME_outer);
end

%% 05 | FUNCTION
% No local functions required.
