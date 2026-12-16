function DATA=read_Analysis_Data(MainDirectory,RFpath,GM_No,GM,NStory,FILENAME,g,SFcurrent,DATA,RECORDERS,subfoldername)
% Read enabled dynamic responses without changing the caller's working folder.
folder=fullfile(RFpath,'Results',subfoldername);
DATA.TimeX=read_RecorderData(fullfile(folder,'Time.out'));
DATA.SDRincrmax=NaN;DATA.PFAincrmax=NaN;

if RECORDERS.SDR==1
    peaks=NaN(1,NStory);
    for story=1:NStory
        DATA.SDR{story}=read_RecorderData(fullfile(folder,sprintf('%s%d_MF.out',FILENAME.SDR,story)));
        if ~isempty(DATA.SDR{story}),peaks(story)=max(abs(DATA.SDR{story}(:,1)));end
    end
    DATA.SDRincrmax=max(peaks);
end

% Acceleration is optional for a fixed-scale dynamic run.
if RECORDERS.RFA==1
    acc=read_RecorderData(fullfile(MainDirectory,'GM.txt'));
    time=DATA.TimeX(:,1);
    DATA.EQ_Inter=get_GM_Kinematics(acc(:),GM.dt{GM_No},time(12:end),g);
    peaks=NaN(1,NStory);
    for floor=1:NStory+1
        DATA.RFA{floor}=read_RecorderData(fullfile(folder,sprintf('%s%d_MF.out',FILENAME.RFA,floor)));
        relative=DATA.RFA{floor}(12:end,1)/g;
        n=min(numel(relative),numel(DATA.EQ_Inter));
        DATA.PFA{floor}=relative(1:n)+SFcurrent*DATA.EQ_Inter(1:n);
        if floor>1 && n>0,peaks(floor-1)=get_Absolute_Acceleration_Peak(time(12:11+n),relative(1:n),acc(:),GM.dt{GM_No},SFcurrent);end
    end
    DATA.PFAincrmax=max(peaks);
end
end
