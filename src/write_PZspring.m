function write_PZspring(INP)

global  MainDirectory 
load(strcat(MainDirectory,'\temp_unpacked'),'NStory','NBay', 'PZ_Multiplier','EL_Multiplier','CompositeX','MF_COLUMNS','MF_BEAMS','Doubler','Splice','trib','ts','Ry_column','Units');

fprintf(INP,'####################################################################################################\n');
fprintf(INP,'#                                          PANEL ZONE SPRINGS                                      #\n');
fprintf(INP,'####################################################################################################\n');
fprintf(INP,'\n');

if PZ_Multiplier==1
    
    fprintf(INP,'# COMMAND SYNTAX \n');
    fprintf(INP,'# Spring_PZ    Element_ID Node_i Node_j E mu fy tw_Col tdp d_Col d_Beam tf_Col bf_Col Ic trib ts Response_ID transfTag; \n');
    fprintf(INP,'\n');

    for Floor=NStory+1:-1:2

        Story=get_PZ_Column_Row(Floor,NStory,Splice);

        for Axis=1:NBay+1

            Bay=max(1,Axis-1);
            
            Section=MF_COLUMNS{Story,Axis};
            [SecDataC,idxC]=load_SecData(Section,Units);
            
            Section=MF_BEAMS{Floor-1,Bay};
            [SecDataB,idxB]=load_SecData(Section,Units);

            node1=400000+Floor*1000+Axis*100+09;
            node2=400000+Floor*1000+Axis*100+10;
            SpringID=900000+Floor*1000+Axis*100+00;

            if     CompositeX == 0
                Response_ID=2;
            elseif CompositeX == 1
                if Axis==1 || Axis==NBay+1
                    Response_ID=1; 
                else
                    Response_ID=0;
                end
            end
            
            fprintf(INP,'Spring_PZ    %d %d %d $E $mu [expr $fy * %.2f * %5.1f] %5.2f  %5.2f %5.2f %5.2f %5.2f %5.2f %5.2f %5.3f %5.3f %d 1; ',SpringID,node1,node2,Ry_column,EL_Multiplier,SecDataC.tw(idxC),Doubler(Floor-1,Axis),SecDataC.d(idxC),SecDataB.d(idxB),SecDataC.tf(idxC),SecDataC.bf(idxC),SecDataC.Ix(idxC),trib,ts,Response_ID);
        
        end
        fprintf(INP,'\n');
    end
    fprintf(INP,'\n');
end