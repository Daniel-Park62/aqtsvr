#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <usrinc/atmi.h>

main(int argc, char *argv[])
{
	char	*sndbuf, *rcvbuf;
	long	rcvlen, sndlen;
	int	ret;

	if (argc < 3) {
		printf("Usage: Label Send-string\n");
		exit(1);
	}

	if ( (ret = tmaxreadenv( "tmax.env",argv[1] )) == -1 ){
		printf( "tmax read env failed\n" );
		exit(1);
	}

	if (tpstart((TPSTART_T *)NULL) == -1){
		printf("tpstart failed\n");
		exit(1);
	}

	if ((sndbuf = (char *)tpalloc("CARRAY", NULL, 200)) == NULL) {
		printf("sendbuf alloc failed !\n");
		tpend();
		exit(1);
	}

	if ((rcvbuf = (char *)tpalloc("CARRAY", NULL, 400)) == NULL) {
		printf("recvbuf alloc failed !\n");
		tpfree((char *)sndbuf);
		tpend();
		exit(1);
	}

	strcpy(sndbuf, argv[2]);
	sndlen = strlen(sndbuf) ;
	if(tpcall("SNBSFINFMS", sndbuf, sndlen, &rcvbuf, &rcvlen, 0)==-1){
		printf("Can't send request to service \n[tperrno(%d) : %s]\n", tperrno,tpstrerror(tperrno));
		tpfree((char *)sndbuf);
		tpfree((char *)rcvbuf);
		tpend();
		exit(1);
	}

	printf("send data: [%ld][%s]\n", sndlen,sndbuf);
	printf("recv data: [%ld][%s]\n", rcvlen,rcvbuf);

	tpfree((char *)sndbuf);
	tpfree((char *)rcvbuf);
	tpend();
}
