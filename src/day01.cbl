       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAY01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO INFILE
             ORGANIZATION IS LINE SEQUENTIAL
             STATUS IS WS-FS-INFILE.
       DATA DIVISION.
       FILE SECTION.
       FD INFILE.
       01 INFILE-REC                   PIC X(03).

       WORKING-STORAGE SECTION.

       01 CONSTANTS.
          05 C-FILE-STATUSES.
             10 C-FS-OK                PIC 99 VALUE 00.
             10 C-FS-MISSING           PIC 99 VALUE 35.

       01 WORKINGSTORAGE.
          05 WS-TOP.
             10 WS-TOP-1.
                15 WS-TOP-1-ID         PIC 9(03).
                15 WS-TOP-1-COUNT      PIC 9(06).
             10 WS-TOP-2.
                15 WS-TOP-2-ID         PIC 9(03).
                15 WS-TOP-2-COUNT      PIC 9(06).
             10 WS-TOP-3.
                15 WS-TOP-3-ID         PIC 9(03).
                15 WS-TOP-3-COUNT      PIC 9(06).
          05 WS-BOTTOM.
             10 WS-BOTTOM-1.
                15 WS-BOTTOM-1-ID      PIC 9(03).
                15 WS-BOTTOM-1-COUNT   PIC 9(06).
             10 WS-BOTTOM-2.
                15 WS-BOTTOM-2-ID      PIC 9(03).
                15 WS-BOTTOM-2-COUNT   PIC 9(06).
             10 WS-BOTTOM-3.
                15 WS-BOTTOM-3-ID      PIC 9(03).
                15 WS-BOTTOM-3-COUNT   PIC 9(06).

          05 WS-ID-PRODUCT-MAX         PIC 9(09).
          05 WS-ID-PRODUCT-MIN         PIC 9(09).

          05 WS-FLAGS.
             10 WS-INFILE-EOF-SW       PIC X.
                88 WS-INFILE-EOF           VALUE 'Y'.

          05 WS-FILE-STATUSES.
             10 WS-FS-INFILE           PIC 99.

       01 TABLES.
          05 TB-COUNTS.
             10 TB-COUNT               PIC 9(06)
                                       OCCURS 999 TIMES
                                       INDEXED BY IX-ID.
          

       PROCEDURE DIVISION.
       
       A-MAIN SECTION.
           PERFORM B-INIT
          
           PERFORM C-PROCESS

           PERFORM Z-END

           CONTINUE.


       B-INIT SECTION.
           INITIALIZE WORKINGSTORAGE
                      TABLES

           OPEN INPUT INFILE

           EVALUATE WS-FS-INFILE
             WHEN C-FS-OK
               CONTINUE
             WHEN C-FS-MISSING
               DISPLAY 'Input file does not exist'
               STOP RUN
             WHEN OTHER
               DISPLAY 'Error opening input file, status=' WS-FS-INFILE
               STOP RUN
           END-EVALUATE

           CONTINUE.


       C-PROCESS SECTION.

      *    Count the IDs in the input file
           PERFORM XA-READ-INFILE
           PERFORM UNTIL WS-INFILE-EOF
             SET IX-ID              TO FUNCTION NUMVAL (INFILE-REC)
             ADD 1                  TO TB-COUNT(IX-ID)

             PERFORM XA-READ-INFILE
           END-PERFORM


      *    Look through the list of IDs for most and least common
           PERFORM VARYING IX-ID FROM 1 BY 1
                   UNTIL IX-ID > 999

      *      Part 1, find the 3 most common IDs
             EVALUATE TRUE
               WHEN TB-COUNT(IX-ID) > WS-TOP-1-COUNT 
                 MOVE WS-TOP-2          TO WS-TOP-3
                 MOVE WS-TOP-1          TO WS-TOP-2

                 MOVE IX-ID             TO WS-TOP-1-ID
                 MOVE TB-COUNT(IX-ID)   TO WS-TOP-1-COUNT
               
               WHEN TB-COUNT(IX-ID) > WS-TOP-2-COUNT 
                 MOVE WS-TOP-2          TO WS-TOP-3

                 MOVE IX-ID             TO WS-TOP-2-ID
                 MOVE TB-COUNT(IX-ID)   TO WS-TOP-2-COUNT

               WHEN TB-COUNT(IX-ID) > WS-TOP-3-COUNT 
                 MOVE IX-ID             TO WS-TOP-3-ID
                 MOVE TB-COUNT(IX-ID)   TO WS-TOP-3-COUNT
             END-EVALUATE

      *      Part 2, find the 3 least common IDs
             EVALUATE TRUE
               WHEN TB-COUNT(IX-ID) = 0
      *          Skip uncounted
                 CONTINUE

               WHEN WS-BOTTOM-1-COUNT = 0
               WHEN TB-COUNT(IX-ID) < WS-BOTTOM-1-COUNT
                 MOVE WS-BOTTOM-2       TO WS-BOTTOM-3
                 MOVE WS-BOTTOM-1       TO WS-BOTTOM-2

                 MOVE IX-ID             TO WS-BOTTOM-1-ID
                 MOVE TB-COUNT(IX-ID)   TO WS-BOTTOM-1-COUNT
               
               WHEN WS-BOTTOM-2-COUNT = 0
               WHEN TB-COUNT(IX-ID) < WS-BOTTOM-2-COUNT 
                 MOVE WS-BOTTOM-2       TO WS-BOTTOM-3

                 MOVE IX-ID             TO WS-BOTTOM-2-ID
                 MOVE TB-COUNT(IX-ID)   TO WS-BOTTOM-2-COUNT

               WHEN WS-BOTTOM-3-COUNT = 0
               WHEN TB-COUNT(IX-ID) < WS-BOTTOM-3-COUNT 
                 MOVE IX-ID             TO WS-BOTTOM-3-ID
                 MOVE TB-COUNT(IX-ID)   TO WS-BOTTOM-3-COUNT
             END-EVALUATE

           END-PERFORM

      *    Calculate the product of the top 3 to get the final ID
           COMPUTE WS-ID-PRODUCT-MAX = WS-TOP-1-ID * WS-TOP-2-ID *
                                                     WS-TOP-3-ID
           COMPUTE WS-ID-PRODUCT-MIN = WS-BOTTOM-1-ID * WS-BOTTOM-2-ID *
                                                        WS-BOTTOM-3-ID

           DISPLAY 'The final ID for part 1 is: ' WS-ID-PRODUCT-MAX
           DISPLAY 'The final ID for part 2 is: ' WS-ID-PRODUCT-MIN
          
           CONTINUE.


       XA-READ-INFILE SECTION.

           READ INFILE
             AT END
               SET WS-INFILE-EOF        TO TRUE
             NOT AT END
               IF WS-FS-INFILE NOT = C-FS-OK
                 DISPLAY 'Got status ' WS-FS-INFILE ' when reading file'
                 STOP RUN
           END-READ

           CONTINUE.


       Z-END SECTION.

           CLOSE INFILE
          
           GOBACK.
