using System.Collections.Generic;

namespace NikunjTextile.Class
{
    public class ChallanCompanyMasterResponse
    {
        public int Code { get; set; }
        public string Message { get; set; }
        public List<ChallanCompanyMaster> listChallanCompanyMaster { get; set; }
    }
}
