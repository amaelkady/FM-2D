function plot_Profile_SSF(GMi,GMj)
% Sum column/gusset shear over common complete rows and mark stopped records.
global MainDirectory
s=load(fullfile(MainDirectory,'temp_unpacked.mat'),'FrameType','NStory','NBay','FILENAME','GM', ...
    'Uncertainty','Parallel','RFpath','Elevation','HalfElevation','YTickLabel','Ws','nRealizations');
nReal=s.nRealizations;if ~s.Uncertainty,nReal=1;end
profiles=NaN((GMj-GMi+1)*nReal,s.NStory);partial=false(size(profiles,1),1);timeout=partial;
for gm=GMi:GMj
    for ri=1:nReal
        row=(gm-GMi)*nReal+ri;name=s.GM.name{gm};
        if s.Uncertainty || s.Parallel,name=sprintf('%s_%d',name,ri);end
        folder=fullfile(s.RFpath,'Results',name);state="COMPLETED";
        metadata=fullfile(folder,'RunResult.mat');
        if isfile(metadata),saved=load(metadata,'RunResult');state=string(saved.RunResult.State);end
        if ~ismember(state,["COMPLETED","COLLAPSE","NONCONVERGED","TIMEOUT"]),continue;end
        partial(row)=ismember(state,["NONCONVERGED","TIMEOUT"]);timeout(row)=state=="TIMEOUT";
        for story=1:s.NStory
            histories={};available=true;
            for axis=1:s.NBay+3
                names={sprintf('%s%d%d.out',s.FILENAME.Column,story,axis)};
                if s.FrameType==2 && axis<=s.NBay+1,names{end+1}=sprintf('%s%d%d.out',s.FILENAME.CGP,story,axis);end
                for k=1:numel(names)
                    file=fullfile(folder,names{k});
                    if ~isfile(file),available=false;break;end
                    data=read_RecorderData(file);if isempty(data),available=false;break;end
                    histories{end+1}=data(:,1);
                end
                if ~available,break;end
            end
            if ~available || isempty(histories),continue;end
            n=min(cellfun(@numel,histories));if n<12,continue;end
            shear=zeros(n-11,1);
            for k=1:numel(histories),shear=shear+histories{k}(12:n);end
            if all(isfinite(shear)),profiles(row,story)=max(abs(shear))/s.Ws;end
        end
    end
end
valid=all(isfinite(profiles),2);
if ~any(valid),error('FM2D:NoUsableResults','No recorded story-shear profiles are available. Enable column-force recorders and rerun.');end
figure('position',[100 100 350 400],'color','white');grid on;box on;hold on;
plot_Response_Profiles(profiles(valid,:),s.HalfElevation,partial(valid),timeout(valid));
xlim([0 max(eps,1.5*max(profiles(valid,:),[],'all'))]);ylim([0 max(s.Elevation)]);
set(gca,'YTick',s.Elevation,'YTickLabel',s.YTickLabel,'FontName','Times','FontSize',14);
ylabel('Elevation');xlabel('Story shear force / \itW\rm_s');
if any(~valid),title(sprintf('%d / %d available results',nnz(valid),numel(valid)),'FontSize',11);end
end
