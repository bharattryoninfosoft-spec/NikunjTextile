using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace NikunjTextile.Class
{
    public class SalesChallanSubDetailInput
    {
        public long SalesChallanSubDetailID { get; set; }
        public int? SaleOrderSubDetailID { get; set; }
        public int? ColourID { get; set; }
        public string ColourName { get; set; }
        public decimal SOQty { get; set; }
        public decimal ChallanPcs { get; set; }
        public bool IsManual { get; set; }
    }

    public class SalesChallanDetailInput
    {
        public long SalesChallanDetailID { get; set; }
        public int SaleOrderDetailID { get; set; }
        public int? DesignID { get; set; }
        public string DesignNo { get; set; }
        public string HSNCode { get; set; }
        public decimal Rate { get; set; }
        public decimal DiscountPerPcs { get; set; }
        public List<SalesChallanSubDetailInput> SubDetails { get; set; }
    }

    public class SalesChallanSaveRequest
    {
        public long SalesChallanID { get; set; }
        public long CompanyId { get; set; }
        public int FinancialYearID { get; set; }
        public string ChallanNo { get; set; }
        public string ChallanDate { get; set; }
        public int SaleOrderID { get; set; }
        public long PartyId { get; set; }
        public string BrokerID { get; set; }
        public string TransportID { get; set; }
        public string TermsAndConditions { get; set; }
        public string Remarks { get; set; }
        public List<SalesChallanDetailInput> Details { get; set; }
    }
}
