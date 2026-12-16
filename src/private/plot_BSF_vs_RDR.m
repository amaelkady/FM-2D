function [X, Y, POC]=plot_BSF_vs_RDR(GM_No, Ri, plotstatus)

arguments
    GM_No      (1,1) {mustBePositive, mustBeInteger}
    Ri         (1,1)
    plotstatus (1,1) {mustBeInteger} = 1 
end

global MainDirectory
load(strcat(MainDirectory,'\temp_unpacked'),'FrameType','Uncertainty','Parallel','PO','ELF','EQ','CDPO','TTH','GM','RFpath','RECORDERS','FILENAME','NBay','Ws','NStory','HBuilding');

    if PO==1;                     SubRFname = 'Pushover';                        
elseif ELF==1;                    SubRFname = 'ELF';                             
elseif EQ==1 && Uncertainty==0;   if Parallel==0; SubRFname = GM.name{GM_No}; else; SubRFname = [GM.name{GM_No},'_1']; end                  
elseif EQ==1 && Uncertainty==1;   SubRFname = [GM.name{GM_No},'_',num2str(Ri)];  
elseif CDPO==1;                   SubRFname = 'Pushover';                        
elseif TTH==1;                    SubRFname = 'Tsunami';                         end

% Read the synchronized complete portion without changing the working folder.
config=struct('FrameType',FrameType,'NBay',NBay,'RECORDERS',RECORDERS,'FILENAME',FILENAME);
% Progression markers use the same row numbers as the raw recorder histories.
if plotstatus==0,config.FirstRow=1;end
[displacement,BSF]=read_BSF_Histories(config,fullfile(RFpath,'Results',SubRFname),sprintf('%s%d_MF.out',FILENAME.Disp,NStory+1));
Disp_MF=displacement;
POC=struct('Ke',NaN,'Ks',NaN,'Vy',NaN,'Vp',NaN,'Vmax',NaN);

if PO==1 || ELF==1
    try
        % get pushover curve key parameters
        X=abs(Disp_MF(:,end)/HBuilding);
        Y=abs(BSF);
        [~,peak]=max(abs(BSF));
        direction=sign(BSF(peak));if direction==0,direction=1;end
        indx=find(direction*BSF < -0.01,1);
        if ~isempty(indx),X(max(1,indx-1):end,:)=[];end
        if ~isempty(indx),Y(max(1,indx-1):end,:)=[];end
        Data = [X Y];
        [POC.Ke, POC.Ks, POC.Vy, POC.Vp, POC.Vmax] = get_backbone_markers(Data);
        POC.indxY   = find(Data(:,2)==POC.Vy);
        POC.indxP   = min(find(Data(:,2)>=POC.Vp));
        POC.indxMax = find(Data(:,2)==POC.Vmax);
    catch

    end
end

%% Plot
if plotstatus==1

    figure('position',[100 100 350 250],'color','white');
    grid on; box on; hold on;
    if PO==1 || ELF==1
        X=abs(Disp_MF(:,end)*100/HBuilding);
        Y=abs(BSF/Ws);
        [~,peak]=max(abs(BSF));
        direction=sign(BSF(peak));if direction==0,direction=1;end
        indx=find(direction*BSF < -0.01,1);
        if ~isempty(indx),X(max(1,indx-1):end,:)=[];end
        if ~isempty(indx),Y(max(1,indx-1):end,:)=[];end
        set(gca,'XLim',[0 max(eps,1.2*max(abs(X)))]);
        set(gca,'YLim',[0 max(0.01,round(1.2*max(abs(Y))*100)/100)]);
    else
        X=(Disp_MF(:,end)*100/HBuilding);
        Y=(BSF/Ws);    
        set(gca,'XLim',[-max(eps,1.2*max(abs(X))) max(eps,1.2*max(abs(X)))]);
        set(gca,'YLim',[-max(0.01,round(1.2*max(abs(Y))*100)/100) max(0.01,round(1.2*max(abs(Y))*100)/100)]);
    end
    
    plot (X, Y,'-k','LineWidth',2);
    set(gca,'FontName','Times','FontSize',14);
    xlabel ('Roof Drift Ratio [% rad]');
    ylabel ('\itBSF\rm /\itW_s');
    if PO==1 || ELF==1
        str{1}=['K_{e} = ', num2str(round(POC.Ke))];
        str{2}=['V_{y} = ', num2str(round(POC.Vy))];
        str{3}=['V_{p} = ', num2str(round(POC.Vp))];
        str{4}=['V_{max} = ', num2str(round(POC.Vmax))];
        text(0.8*max(abs(X)), 0.7*max(0.01,round(1.2*max(abs(Y))*100)/100),  str)
    elseif EQ==1
        plot ([-max(abs(X))*1.5 max(abs(X))*1.5],[0 0], '-k','linewidth',0.5);
        plot ([0 0],[-max(abs(Y))*1.5 max(abs(Y))*1.5], '-k','linewidth',0.5);
    end
    drawnow

else

    if PO==1 || ELF==1
        X=abs(Disp_MF(:,end)*100/HBuilding);
        [~,indxMax]=max(abs(BSF));
        if BSF(indxMax)<0; Y=(-BSF/Ws); else; Y=(BSF/Ws); end 
    else
        X=(Disp_MF(:,end)*100/HBuilding);
        Y=(BSF/Ws);    
    end

end